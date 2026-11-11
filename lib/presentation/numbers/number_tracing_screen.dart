import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/numbers_data.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/magical_living_background.dart';
import '../shared/widgets/tracing_canvas_widget.dart';

class NumberTracingScreen extends StatefulWidget {
  final int initialNumber;

  const NumberTracingScreen({
    Key? key,
    this.initialNumber = 1,
  }) : super(key: key);

  @override
  State<NumberTracingScreen> createState() => _NumberTracingScreenState();
}

class _NumberTracingScreenState extends State<NumberTracingScreen> {
  late int _currentNumber;
  final int _maxNumber = 20; // 1-20 tracing initially

  @override
  void initState() {
    super.initState();
    _currentNumber = (Get.arguments is int) ? (Get.arguments as int) : widget.initialNumber;
    if (_currentNumber < 1 || _currentNumber > _maxNumber) {
      _currentNumber = 1;
    }
  }

  void _onTracingCompleted() {
    final skillId = 'number_${_currentNumber}_tracing';

    SkillMasteryService.to.recordAttempt(
      skillId: skillId,
      category: 'numbers',
      title: 'Trace Number $_currentNumber',
      isCorrect: true,
      timeSpentSeconds: 15,
    );

    ProgressService.to.addVisitedNumber(_currentNumber);
    ProgressService.to.addXP(20);
    ProgressService.to.addStar();
  }

  @override
  Widget build(BuildContext context) {
    final numberItem = NumbersData.numbers.firstWhere(
      (n) => n.number == _currentNumber,
      orElse: () => NumbersData.numbers.first,
    );

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Column(
          children: [
            GradientAppBar(
              title: "Trace Number $_currentNumber 🔢",
              gradient: AppColors.magicalPurpleGradient,
              showLeading: true,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: TracingCanvasWidget(
                      key: ValueKey("number_$_currentNumber"),
                      character: "$_currentNumber",
                      title: "${numberItem.word.toUpperCase()} 🌟",
                      primaryColor: AppColors.numbersGradient[(_currentNumber - 1) % AppColors.numbersGradient.length],
                      onCompleted: _onTracingCompleted,
                      onPrevious: _currentNumber > 1
                          ? () => setState(() => _currentNumber--)
                          : null,
                      onNext: _currentNumber < _maxNumber
                          ? () => setState(() => _currentNumber++)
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
