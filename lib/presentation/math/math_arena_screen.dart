import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';
import '../../services/adaptive_difficulty_service.dart';

enum MathMode {
  addition,
  subtraction,
  comparison,
  multiplication,
}

class MathArenaScreen extends StatefulWidget {
  const MathArenaScreen({Key? key}) : super(key: key);

  @override
  State<MathArenaScreen> createState() => _MathArenaScreenState();
}

class _MathArenaScreenState extends State<MathArenaScreen> {
  MathMode _mode = MathMode.addition;

  int _num1 = 2;
  int _num2 = 3;
  String _operatorSymbol = '+';
  int _correctAnswer = 5;
  List<int> _options = [];
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _generateQuestion();
  }

  void _generateQuestion() {
    final diff = AdaptiveDifficultyService.to.getDifficulty('math');
    final rand = Random();
    int maxNum = diff == DifficultyTier.hard ? 20 : (diff == DifficultyTier.medium ? 10 : 5);

    setState(() {
      _isCorrect = null;

      switch (_mode) {
        case MathMode.addition:
          _operatorSymbol = '+';
          _num1 = rand.nextInt(maxNum) + 1;
          _num2 = rand.nextInt(maxNum) + 1;
          _correctAnswer = _num1 + _num2;
          break;
        case MathMode.subtraction:
          _operatorSymbol = '-';
          final a = rand.nextInt(maxNum) + 1;
          final b = rand.nextInt(maxNum) + 1;
          _num1 = max(a, b);
          _num2 = min(a, b);
          _correctAnswer = _num1 - _num2;
          break;
        case MathMode.multiplication:
          _operatorSymbol = '×';
          _num1 = rand.nextInt(5) + 1;
          _num2 = rand.nextInt(5) + 1;
          _correctAnswer = _num1 * _num2;
          break;
        case MathMode.comparison:
          _operatorSymbol = '?';
          _num1 = rand.nextInt(maxNum) + 1;
          _num2 = rand.nextInt(maxNum) + 1;
          _correctAnswer = _num1 > _num2 ? 1 : (_num1 < _num2 ? 2 : 3);
          break;
      }

      // Generate 3 options
      if (_mode == MathMode.comparison) {
        _options = [1, 2, 3]; // 1: >, 2: <, 3: =
      } else {
        final set = <int>{_correctAnswer};
        while (set.length < 3) {
          final offset = rand.nextInt(5) - 2;
          final opt = max(0, _correctAnswer + (offset == 0 ? 1 : offset));
          set.add(opt);
        }
        _options = set.toList()..shuffle();
      }
    });

    if (_mode != MathMode.comparison) {
      TtsService.to.speak("What is $_num1 $_operatorSymbol $_num2?");
    }
  }

  void _handleOption(int selected) {
    if (_isCorrect != null) return;

    final correct = selected == _correctAnswer;
    setState(() => _isCorrect = correct);

    AdaptiveDifficultyService.to.recordAttempt(domain: 'math', isCorrect: correct);

    if (correct) {
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Great job! That is correct!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Oops, good try!");
    }

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) _generateQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Math Arena ➕",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Mode Selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildModeChip("Addition ➕", MathMode.addition),
                    const SizedBox(width: 8),
                    _buildModeChip("Subtraction ➖", MathMode.subtraction),
                    const SizedBox(width: 8),
                    _buildModeChip("Comparison ⚖️", MathMode.comparison),
                    const SizedBox(width: 8),
                    _buildModeChip("Multiplication ✖️", MathMode.multiplication),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Question Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.bgMid,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: _isCorrect == null
                        ? AppColors.purplePrimary.withOpacity(0.3)
                        : (_isCorrect! ? AppColors.buttonGreen : AppColors.coral),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0C000000),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _mode == MathMode.comparison
                          ? "$_num1  [ ? ]  $_num2"
                          : "$_num1  $_operatorSymbol  $_num2  =  ?",
                      style: AppTextStyles.displayLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Visual Item Clue
                    if (_mode != MathMode.comparison && _num1 <= 10 && _num2 <= 10) ...[
                      Text(
                        "${'🍎 ' * _num1} $_operatorSymbol ${'🍎 ' * _num2}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 40),
              Text(
                "Choose the correct answer:",
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 20),

              // Answer Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _options.map((opt) {
                  String label = "$opt";
                  if (_mode == MathMode.comparison) {
                    if (opt == 1) label = ">";
                    if (opt == 2) label = "<";
                    if (opt == 3) label = "=";
                  }

                  return GestureDetector(
                    onTap: () => _handleOption(opt),
                    child: Container(
                      width: 88,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.purplePrimary, Color(0xFF6366F1)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purplePrimary.withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeChip(String label, MathMode mode) {
    final isSelected = _mode == mode;
    return GestureDetector(
      onTap: () {
        HapticUtil.selection();
        setState(() {
          _mode = mode;
          _generateQuestion();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.purplePrimary : AppColors.bgMid,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.purplePrimary : AppColors.borderLight),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
