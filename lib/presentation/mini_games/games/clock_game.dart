import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/tts_service.dart';
import '../../../services/progress_service.dart';

class ClockGame extends StatefulWidget {
  const ClockGame({Key? key}) : super(key: key);

  @override
  State<ClockGame> createState() => _ClockGameState();
}

class _ClockGameState extends State<ClockGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 5;

  late int _hour;
  late int _minute;
  late String _correctTimeStr;
  late List<String> _options;
  int? _selectedIdx;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generateClock();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _generateClock() {
    _hour = _random.nextInt(12) + 1;
    final mins = [0, 30];
    _minute = mins[_random.nextInt(mins.length)];
    _correctTimeStr = "$_hour:${_minute.toString().padLeft(2, '0')}";

    final set = <String>{_correctTimeStr};
    while (set.length < 3) {
      final h = _random.nextInt(12) + 1;
      final m = mins[_random.nextInt(mins.length)];
      set.add("$h:${m.toString().padLeft(2, '0')}");
    }

    _options = set.toList()..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("What time does the clock show?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _options[index];
    final correct = opt == _correctTimeStr;

    setState(() {
      _selectedIdx = index;
      _isCorrect = correct;
    });

    if (correct) {
      _score += 20;
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Tick tock! Exactly $_correctTimeStr!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Look at the hour hand and minute hand!");
    }

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _generateClock();
        });
      } else {
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('clock_game', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("⏰✨", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Time Master! 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Score: $_score Points", style: const TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  setState(() {
                    _score = 0;
                    _round = 1;
                    _generateClock();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Play Again 🔄", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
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
          "Clock Game ⏰",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text("Round $_round/$_totalRounds", style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    "Read the clock and tap the right digital time:",
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  // Mini Analog Clock
                  Center(
                    child: SizedBox(
                      width: 180,
                      height: 180,
                      child: CustomPaint(
                        painter: _MiniClockPainter(hour: _hour, minute: _minute),
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),

                  // 3 Digital Time Options
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_options.length, (i) {
                      final opt = _options[i];
                      final isSelected = _selectedIdx == i;
                      Color borderColor = AppColors.borderLight;
                      if (isSelected && _isCorrect != null) {
                        borderColor = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                      }

                      return GestureDetector(
                        onTap: () => _chooseOption(i),
                        child: Container(
                          width: 96,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.bgMid,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1.5),
                            boxShadow: const [
                              BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              opt,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.purplePrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [AppColors.gold, AppColors.coral, AppColors.buttonGreen],
          ),
        ],
      ),
    );
  }
}

class _MiniClockPainter extends CustomPainter {
  final int hour;
  final int minute;

  _MiniClockPainter({required this.hour, required this.minute});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final dialPaint = Paint()
      ..color = const Color(0xFF1E1B4B)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, dialPaint);

    final borderPaint = Paint()
      ..color = AppColors.lavender
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, borderPaint);

    final pinPaint = Paint()..color = AppColors.gold;
    canvas.drawCircle(center, 5, pinPaint);

    // Hour Hand
    final hourAngle = ((hour % 12) + (minute / 60.0)) * (2 * pi / 12) - (pi / 2);
    final hourHandLength = radius * 0.5;
    canvas.drawLine(
      center,
      Offset(center.dx + cos(hourAngle) * hourHandLength, center.dy + sin(hourAngle) * hourHandLength),
      Paint()..color = AppColors.coral..strokeWidth = 5..strokeCap = StrokeCap.round,
    );

    // Minute Hand
    final minuteAngle = (minute / 60.0) * (2 * pi) - (pi / 2);
    final minuteHandLength = radius * 0.72;
    canvas.drawLine(
      center,
      Offset(center.dx + cos(minuteAngle) * minuteHandLength, center.dy + sin(minuteAngle) * minuteHandLength),
      Paint()..color = AppColors.buttonGreen..strokeWidth = 3.5..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniClockPainter oldDelegate) =>
      oldDelegate.hour != hour || oldDelegate.minute != minute;
}
