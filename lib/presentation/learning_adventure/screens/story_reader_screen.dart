import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/models/story_model.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../../services/tts_service.dart';
import '../../shared/widgets/gradient_app_bar.dart';

class StoryReaderScreen extends StatefulWidget {
  final StoryModel story;

  const StoryReaderScreen({
    Key? key,
    required this.story,
  }) : super(key: key);

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> with WidgetsBindingObserver {
  late ConfettiController _confetti;
  int _currentSceneIndex = 0;
  int? _selectedAnswerIndex;
  bool? _isQuestionCorrect;
  String _tappedEmoji = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _playCurrentSceneNarration();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      KidVoiceService.to.stop();
      TtsService.to.stop();
    }
  }

  void _playCurrentSceneNarration() {
    KidVoiceService.to.stop();
    final scene = widget.story.scenes[_currentSceneIndex];
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        KidVoiceService.to.speak(scene.narration);
      }
    });
  }

  void _onInteractiveEmojiTap(String emoji) {
    HapticUtil.light();
    AudioService.to.playTap();
    setState(() {
      _tappedEmoji = emoji;
    });

    KidVoiceService.to.speak(emoji);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _tappedEmoji = '');
    });
  }

  void _handleQuestionOptionTap(int index) {
    if (_selectedAnswerIndex != null) return;

    final scene = widget.story.scenes[_currentSceneIndex];
    final isCorrect = index == scene.correctOptionIndex;

    HapticUtil.light();
    setState(() {
      _selectedAnswerIndex = index;
      _isQuestionCorrect = isCorrect;
    });

    if (isCorrect) {
      AudioService.to.playStar();
      ProgressService.to.addXP(20);
      ProgressService.to.addStar();
      KidVoiceService.to.speak("That's right! Wonderful listening!");
    } else {
      KidVoiceService.to.speak("Almost! Listen to the story once more!");
    }
  }

  void _nextScene() {
    HapticUtil.light();
    if (_currentSceneIndex < widget.story.scenes.length - 1) {
      setState(() {
        _currentSceneIndex++;
        _selectedAnswerIndex = null;
        _isQuestionCorrect = null;
      });
      _playCurrentSceneNarration();
    } else {
      _finishStory();
    }
  }

  void _previousScene() {
    if (_currentSceneIndex > 0) {
      HapticUtil.light();
      setState(() {
        _currentSceneIndex--;
        _selectedAnswerIndex = null;
        _isQuestionCorrect = null;
      });
      _playCurrentSceneNarration();
    }
  }

  void _finishStory() {
    _confetti.play();
    ProgressService.to.addCoins(40);
    ProgressService.to.addXP(60);
    ProgressService.to.addStar();
    ProgressService.to.advanceDailyChallengeManual('read_stories');

    SkillMasteryService.to.recordAttempt(
      skillId: widget.story.id,
      category: 'stories',
      title: widget.story.title,
      isCorrect: true,
      timeSpentSeconds: 45,
    );

    KidVoiceService.to.speak("The end! You read the whole story! Great job!");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        title: const Text(
          "📖 Story Completed! 🏆",
          style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.gold, fontSize: 24.0),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.story.coverEmoji, style: const TextStyle(fontSize: 50.0)),
            const SizedBox(height: 12.0),
            Text(
              "You finished '${widget.story.title}'!\nEarned +60 XP & +40 Coins 🪙",
              style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                KidVoiceService.to.stop();
                TtsService.to.stop();
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              ),
              child: const Text(
                "Great! 🚀",
                style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.bgDark, fontSize: 16.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confetti.dispose();
    KidVoiceService.to.stop();
    TtsService.to.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.story.scenes[_currentSceneIndex];
    final storyColor = Color(widget.story.colorHex);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        KidVoiceService.to.stop();
        TtsService.to.stop();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: widget.story.title,
                  gradient: [storyColor, storyColor.withOpacity(0.7)],
                  showLeading: true,
                  onLeadingPressed: () {
                    KidVoiceService.to.stop();
                    TtsService.to.stop();
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Get.back();
                    }
                  },
                  trailing: IconButton(
                    onPressed: _playCurrentSceneNarration,
                    icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
                  ),
                ),

              // Progress dots
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.story.scenes.length, (i) {
                    final isActive = i == _currentSceneIndex;
                    return Container(
                      width: isActive ? 24.0 : 8.0,
                      height: 8.0,
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.gold : Colors.white24,
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                    );
                  }),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  child: Column(
                    children: [
                      // Big Visual Scene Illustration Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 28.0),
                        decoration: BoxDecoration(
                          color: storyColor.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(28.0),
                          border: Border.all(color: storyColor.withOpacity(0.4), width: 2.0),
                          boxShadow: [
                            BoxShadow(
                              color: storyColor.withOpacity(0.2),
                              blurRadius: 16.0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            scene.illustrationEmoji,
                            style: const TextStyle(fontSize: 72.0),
                          ),
                        ),
                      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                      const SizedBox(height: 16.0),

                      // Interactive elements row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: scene.interactiveEmojis.map((emoji) {
                          final isTapped = _tappedEmoji == emoji;
                          return GestureDetector(
                            onTap: () => _onInteractiveEmojiTap(emoji),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 6.0),
                              padding: const EdgeInsets.all(10.0),
                              decoration: BoxDecoration(
                                color: isTapped ? AppColors.gold.withOpacity(0.3) : Colors.white10,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isTapped ? AppColors.gold : Colors.white24,
                                ),
                              ),
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 26.0),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16.0),

                      // Narration Text Container
                      Container(
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: AppColors.bgMid,
                          borderRadius: BorderRadius.circular(22.0),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              scene.title,
                              style: AppTextStyles.bodyLargeBold.copyWith(
                                color: AppColors.gold,
                                fontSize: 18.0,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              scene.narration,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white,
                                fontSize: 16.0,
                                height: 1.45,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16.0),

                      // Checkpoint question if scene has one
                      if (scene.hasQuestion)
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(color: AppColors.mint.withOpacity(0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "❓ ${scene.questionPrompt!}",
                                style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.mint),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12.0),
                              Wrap(
                                spacing: 8.0,
                                runSpacing: 8.0,
                                alignment: WrapAlignment.center,
                                children: List.generate(scene.questionOptions!.length, (idx) {
                                  final opt = scene.questionOptions![idx];
                                  final isSelected = _selectedAnswerIndex == idx;
                                  final isCorrect = idx == scene.correctOptionIndex;

                                  Color btnBg = Colors.white10;
                                  if (isSelected) {
                                    btnBg = isCorrect ? AppColors.mint : Colors.orangeAccent;
                                  }

                                  return GestureDetector(
                                    onTap: () => _handleQuestionOptionTap(idx),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                                      decoration: BoxDecoration(
                                        color: btnBg,
                                        borderRadius: BorderRadius.circular(14.0),
                                      ),
                                      child: Text(
                                        opt,
                                        style: AppTextStyles.bodySmallBold.copyWith(
                                          color: isSelected && isCorrect ? AppColors.bgDark : Colors.white,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 24.0),

                      // Navigation buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (_currentSceneIndex > 0)
                            ElevatedButton.icon(
                              onPressed: _previousScene,
                              icon: const Icon(Icons.arrow_back_rounded),
                              label: const Text("Back"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white12,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                              ),
                            )
                          else
                            const SizedBox(width: 80.0),
                          ElevatedButton.icon(
                            onPressed: _nextScene,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: Text(_currentSceneIndex == widget.story.scenes.length - 1 ? "Finish 🌟" : "Next"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mint,
                              foregroundColor: AppColors.bgDark,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20.0),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              colors: const [AppColors.gold, AppColors.mint, AppColors.coral, AppColors.skyBlue],
            ),
          ),
        ],
      ),
    ),
  );
}
}
