import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/phonics_data.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/magical_living_background.dart';
import '../shared/widgets/tracing_canvas_widget.dart';

class LetterTracingScreen extends StatefulWidget {
  final int initialIndex;

  const LetterTracingScreen({
    Key? key,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<LetterTracingScreen> createState() => _LetterTracingScreenState();
}

class _LetterTracingScreenState extends State<LetterTracingScreen> {
  late int _currentIndex;
  bool _isUppercase = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = (Get.arguments is int) ? (Get.arguments as int) : widget.initialIndex;
    if (_currentIndex < 0 || _currentIndex >= PhonicsData.letters.length) {
      _currentIndex = 0;
    }
  }

  void _onTracingCompleted() {
    final phonics = PhonicsData.letters[_currentIndex];
    final skillId = 'letter_${phonics.letter.toLowerCase()}_tracing';

    SkillMasteryService.to.recordAttempt(
      skillId: skillId,
      category: 'alphabet',
      title: 'Trace Letter ${phonics.letter}',
      isCorrect: true,
      timeSpentSeconds: 15,
    );

    ProgressService.to.addXP(20);
    ProgressService.to.addStar();
  }

  @override
  Widget build(BuildContext context) {
    final phonics = PhonicsData.letters[_currentIndex];
    final displayChar = _isUppercase ? phonics.uppercase : phonics.lowercase;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Column(
          children: [
            GradientAppBar(
              title: "Trace Letter ${phonics.letter} ✍️",
              gradient: AppColors.magicalPurpleGradient,
              showLeading: true,
              trailing: Container(
                margin: const EdgeInsets.only(right: 4.0),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _isUppercase = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: _isUppercase ? AppColors.gold : Colors.transparent,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Text(
                          "A",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            color: _isUppercase ? AppColors.textPrimary : Colors.white,
                            fontSize: 15.0,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _isUppercase = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: !_isUppercase ? AppColors.gold : Colors.transparent,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Text(
                          "a",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            color: !_isUppercase ? AppColors.textPrimary : Colors.white,
                            fontSize: 15.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: TracingCanvasWidget(
                      key: ValueKey("${displayChar}_$_currentIndex"),
                      character: displayChar,
                      title: "${phonics.emoji} ${phonics.word}",
                      primaryColor: Color(phonics.colorHex),
                      onCompleted: _onTracingCompleted,
                      onPrevious: _currentIndex > 0
                          ? () => setState(() => _currentIndex--)
                          : null,
                      onNext: _currentIndex < PhonicsData.letters.length - 1
                          ? () => setState(() => _currentIndex++)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
