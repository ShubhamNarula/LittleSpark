import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';

enum MathStage { recognition, counting, comparison, addition, subtraction }

class EarlyMathScreen extends StatefulWidget {
  const EarlyMathScreen({Key? key}) : super(key: key);

  @override
  State<EarlyMathScreen> createState() => _EarlyMathScreenState();
}

class _EarlyMathScreenState extends State<EarlyMathScreen> {
  final Random _random = Random();
  late ConfettiController _confetti;

  MathStage _currentStage = MathStage.counting;
  int _score = 0;
  int _round = 1;
  final int _totalRoundsPerStage = 5;

  // Stage 2: Counting state
  int _targetCount = 4;
  int _countedSoFar = 0;

  // Stage 3: More vs Less state
  int _leftCount = 3;
  int _rightCount = 5;
  bool _askForMore = true;

  // Stage 4 & 5: Addition / Subtraction state
  int _num1 = 2;
  int _num2 = 1;
  List<int> _mathOptions = [3, 4, 2];
  int? _selectedMathOption;
  bool? _isMathCorrect;
  String _mathFeedback = '';

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _setupStageGame();
  }

  void _setupStageGame() {
    _countedSoFar = 0;
    _selectedMathOption = null;
    _isMathCorrect = null;
    _mathFeedback = '';

    switch (_currentStage) {
      case MathStage.recognition:
        _num1 = _random.nextInt(10) + 1;
        KidVoiceService.to.speak("Number $_num1. Can you find number $_num1?");
        break;

      case MathStage.counting:
        _targetCount = _random.nextInt(6) + 2; // 2 to 7
        KidVoiceService.to.speak("Tap and count the stars! Let's count to $_targetCount.");
        break;

      case MathStage.comparison:
        _leftCount = _random.nextInt(6) + 1;
        do {
          _rightCount = _random.nextInt(6) + 1;
        } while (_rightCount == _leftCount);

        _askForMore = _random.nextBool();
        final prompt = _askForMore
            ? "Which side has MORE apples?"
            : "Which side has FEWER apples?";
        KidVoiceService.to.speak(prompt);
        break;

      case MathStage.addition:
        _num1 = _random.nextInt(4) + 1;
        _num2 = _random.nextInt(4) + 1;
        final sum = _num1 + _num2;
        _mathOptions = [sum, sum + 1, (sum - 1).clamp(1, 10)]..shuffle(_random);
        KidVoiceService.to.speak("What is $_num1 plus $_num2?");
        break;

      case MathStage.subtraction:
        _num1 = _random.nextInt(5) + 3; // 3 to 7
        _num2 = _random.nextInt(_num1 - 1) + 1; // 1 to num1-1
        final diff = _num1 - _num2;
        _mathOptions = [diff, diff + 1, (diff - 1).clamp(1, 10)]..shuffle(_random);
        KidVoiceService.to.speak("What is $_num1 take away $_num2?");
        break;
    }
  }

  void _onCountItemTap(int index) {
    if (_countedSoFar >= _targetCount) return;

    HapticUtil.light();
    setState(() {
      _countedSoFar++;
    });

    AudioService.to.playStar();
    KidVoiceService.to.speak("$_countedSoFar");

    if (_countedSoFar == _targetCount) {
      _triggerSuccess("🎉 Super! You counted all $_targetCount stars!");
    }
  }

  void _onComparisonTap(bool selectedLeft) {
    HapticUtil.light();
    final isCorrect = _askForMore
        ? (selectedLeft ? _leftCount > _rightCount : _rightCount > _leftCount)
        : (selectedLeft ? _leftCount < _rightCount : _rightCount < _leftCount);

    if (isCorrect) {
      _triggerSuccess("🌟 Correct! You found the right group!");
    } else {
      KidVoiceService.to.speak("Almost! Count both sides and try again!");
    }
  }

  void _onMathOptionTap(int option) {
    if (_selectedMathOption != null) return;

    HapticUtil.light();
    final correctAnswer = _currentStage == MathStage.addition ? (_num1 + _num2) : (_num1 - _num2);
    final isCorrect = option == correctAnswer;

    setState(() {
      _selectedMathOption = option;
      _isMathCorrect = isCorrect;
    });

    if (isCorrect) {
      _triggerSuccess("🎉 Great job! The answer is $correctAnswer!");
    } else {
      setState(() {
        _mathFeedback = "✨ Try again! Let's count the fruits!";
      });
      KidVoiceService.to.speak("Almost! Try once more!");
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) {
          setState(() {
            _selectedMathOption = null;
            _isMathCorrect = null;
            _mathFeedback = '';
          });
        }
      });
    }
  }

  void _triggerSuccess(String message) {
    _score += 20;
    HapticUtil.heavy();
    AudioService.to.playStar();
    _confetti.play();

    ProgressService.to.addXP(20);
    ProgressService.to.addStar();
    SkillMasteryService.to.recordAttempt(
      skillId: 'math_${_currentStage.name}_$_round',
      category: 'math',
      title: 'Early Math: ${_currentStage.name}',
      isCorrect: true,
    );

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        if (_round < _totalRoundsPerStage) {
          setState(() {
            _round++;
            _setupStageGame();
          });
        } else {
          _advanceToNextStage();
        }
      }
    });
  }

  void _advanceToNextStage() {
    ProgressService.to.addCoins(30);
    ProgressService.to.addXP(40);

    final stages = MathStage.values;
    final nextIndex = stages.indexOf(_currentStage) + 1;

    if (nextIndex < stages.length) {
      setState(() {
        _currentStage = stages[nextIndex];
        _round = 1;
        _setupStageGame();
      });
    } else {
      _showAllStagesCompleteDialog();
    }
  }

  void _showAllStagesCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        title: const Text(
          "🌟 Math Explorer Star! 🏆",
          style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.gold, fontSize: 24.0),
          textAlign: TextAlign.center,
        ),
        content: Text(
          "You completed all early math stages!\nTotal Score: $_score ⭐",
          style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              ),
              child: const Text(
                "Finish 🚀",
                style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.bgDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          Column(
            children: [
              GradientAppBar(
                title: "Early Math Explorer 🔢",
                gradient: const [Color(0xFF10B981), Color(0xFF3B82F6)],
                showLeading: true,
              ),

              // Stage Selector Tabs
              Container(
                height: 48.0,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  children: [
                    _buildStageTab("⭐ Counting", MathStage.counting),
                    _buildStageTab("⚖️ More/Less", MathStage.comparison),
                    _buildStageTab("➕ Addition", MathStage.addition),
                    _buildStageTab("➖ Subtraction", MathStage.subtraction),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: _buildStageContent(),
                ),
              ),
            ],
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 25,
              colors: const [AppColors.gold, AppColors.mint, AppColors.coral, AppColors.skyBlue],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageTab(String title, MathStage stage) {
    final isSelected = _currentStage == stage;
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        setState(() {
          _currentStage = stage;
          _round = 1;
          _setupStageGame();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.purplePrimary : AppColors.bgMid,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isSelected ? AppColors.purplePrimary : AppColors.borderLight,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'FredokaOne',
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontSize: 14.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageContent() {
    switch (_currentStage) {
      case MathStage.counting:
        return _buildCountingStage();
      case MathStage.comparison:
        return _buildComparisonStage();
      case MathStage.addition:
        return _buildAdditionStage();
      case MathStage.subtraction:
        return _buildSubtractionStage();
      default:
        return _buildCountingStage();
    }
  }

  Widget _buildCountingStage() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(color: AppColors.borderLight, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Text(
                "Tap and Count to $_targetCount ⭐",
                style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8.0),
              Text(
                "Counted: $_countedSoFar / $_targetCount",
                style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.warningOrange),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28.0),

        Wrap(
          spacing: 18.0,
          runSpacing: 18.0,
          alignment: WrapAlignment.center,
          children: List.generate(_targetCount, (i) {
            final isTapped = i < _countedSoFar;
            return GestureDetector(
              onTap: () => _onCountItemTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 72.0,
                height: 72.0,
                decoration: BoxDecoration(
                  color: isTapped ? AppColors.gold.withOpacity(0.25) : AppColors.bgMid,
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: isTapped ? AppColors.gold : AppColors.borderLight,
                    width: 2.0,
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                  ],
                ),
                child: Center(
                  child: Text(
                    isTapped ? "⭐" : "✨",
                    style: const TextStyle(fontSize: 34.0),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildComparisonStage() {
    final prompt = _askForMore ? "Which side has MORE apples? 🍎" : "Which side has FEWER apples? 🍎";

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(color: AppColors.borderLight, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Text(
            prompt,
            style: AppTextStyles.displaySmall.copyWith(fontSize: 20.0, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24.0),

        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _onComparisonTap(true),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgMid,
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(color: AppColors.borderLight, width: 2.0),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    alignment: WrapAlignment.center,
                    children: List.generate(_leftCount, (_) => const Text("🍎", style: TextStyle(fontSize: 30.0))),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: GestureDetector(
                onTap: () => _onComparisonTap(false),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgMid,
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(color: AppColors.borderLight, width: 2.0),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    alignment: WrapAlignment.center,
                    children: List.generate(_rightCount, (_) => const Text("🍎", style: TextStyle(fontSize: 30.0))),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdditionStage() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(color: AppColors.borderLight, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Text(
                "Visual Addition ➕",
                style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Wrap(
                    spacing: 4.0,
                    children: List.generate(_num1, (_) => const Text("🍎", style: TextStyle(fontSize: 24.0))),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text("➕", style: AppTextStyles.displaySmall.copyWith(color: AppColors.warningOrange, fontSize: 24.0)),
                  ),
                  Wrap(
                    spacing: 4.0,
                    children: List.generate(_num2, (_) => const Text("🍎", style: TextStyle(fontSize: 24.0))),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text("=", style: AppTextStyles.displaySmall.copyWith(color: AppColors.textSecondary, fontSize: 24.0)),
                  ),
                  Text("?", style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 28.0)),
                ],
              ),
              const SizedBox(height: 6.0),
              Text(
                "$_num1 + $_num2 = ?",
                style: AppTextStyles.displayMedium.copyWith(fontSize: 28.0, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24.0),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _mathOptions.map((opt) {
            final isSelected = _selectedMathOption == opt;
            final isCorrect = opt == (_num1 + _num2);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: GestureDetector(
                onTap: () => _onMathOptionTap(opt),
                child: Container(
                  width: 76.0,
                  height: 76.0,
                  decoration: BoxDecoration(
                    color: isSelected ? (isCorrect ? AppColors.buttonGreen : AppColors.warningOrange) : AppColors.bgMid,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppColors.borderLight,
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "$opt",
                      style: TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 32.0,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (_mathFeedback.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(
              _mathFeedback,
              style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.warningOrange),
            ),
          ),
      ],
    );
  }

  Widget _buildSubtractionStage() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(color: AppColors.borderLight, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Text(
                "Visual Subtraction ➖",
                style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Wrap(
                    spacing: 4.0,
                    children: List.generate(_num1, (_) => const Text("🍎", style: TextStyle(fontSize: 24.0))),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text("➖", style: AppTextStyles.displaySmall.copyWith(color: AppColors.coral, fontSize: 24.0)),
                  ),
                  Wrap(
                    spacing: 4.0,
                    children: List.generate(_num2, (_) => const Text("🍎", style: TextStyle(fontSize: 24.0))),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text("=", style: AppTextStyles.displaySmall.copyWith(color: AppColors.textSecondary, fontSize: 24.0)),
                  ),
                  Text("?", style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 28.0)),
                ],
              ),
              const SizedBox(height: 6.0),
              Text(
                "$_num1 - $_num2 = ?",
                style: AppTextStyles.displayMedium.copyWith(fontSize: 28.0, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24.0),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _mathOptions.map((opt) {
            final isSelected = _selectedMathOption == opt;
            final isCorrect = opt == (_num1 - _num2);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: GestureDetector(
                onTap: () => _onMathOptionTap(opt),
                child: Container(
                  width: 76.0,
                  height: 76.0,
                  decoration: BoxDecoration(
                    color: isSelected ? (isCorrect ? AppColors.buttonGreen : AppColors.warningOrange) : AppColors.bgMid,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppColors.borderLight,
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "$opt",
                      style: TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 32.0,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (_mathFeedback.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(
              _mathFeedback,
              style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.warningOrange),
            ),
          ),
      ],
    );
  }
}
