import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class TimeWorldScreen extends StatefulWidget {
  const TimeWorldScreen({Key? key}) : super(key: key);

  @override
  State<TimeWorldScreen> createState() => _TimeWorldScreenState();
}

class _TimeWorldScreenState extends State<TimeWorldScreen> {
  int _hour = 3;
  int _minute = 0;

  void _incrementHour() {
    HapticUtil.selection();
    setState(() => _hour = _hour == 12 ? 1 : _hour + 1);
    _speakTime();
  }

  void _decrementHour() {
    HapticUtil.selection();
    setState(() => _hour = _hour == 1 ? 12 : _hour - 1);
    _speakTime();
  }

  void _toggleMinutes() {
    HapticUtil.selection();
    setState(() {
      if (_minute == 0) {
        _minute = 15;
      } else if (_minute == 15) {
        _minute = 30;
      } else if (_minute == 30) {
        _minute = 45;
      } else {
        _minute = 0;
      }
    });
    _speakTime();
  }

  void _speakTime() {
    String words = "";
    if (_minute == 0) {
      words = "$_hour O'Clock";
    } else if (_minute == 30) {
      words = "Half past $_hour";
    } else if (_minute == 15) {
      words = "Quarter past $_hour";
    } else if (_minute == 45) {
      words = "Quarter to ${_hour == 12 ? 1 : _hour + 1}";
    }
    TtsService.to.speak(words);
    ProgressService.to.addXP(3);
  }

  @override
  Widget build(BuildContext context) {
    final minuteStr = _minute.toString().padLeft(2, '0');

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
          "Time World ⏰",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                "Explore the Clock!",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.textPrimary, fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text(
                "Change the hands to hear what time it is",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // Analog Clock Custom Canvas
              Center(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: CustomPaint(
                    painter: _ClockPainter(hour: _hour, minute: _minute),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Digital Time Display Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.bgMid,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.lavender.withOpacity(0.5), width: 2),
                ),
                child: Text(
                  "$_hour:$minuteStr",
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Controls for Hour and Minute
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _decrementHour,
                    icon: const Icon(Icons.remove, size: 18),
                    label: const Text("Hour -"),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _incrementHour,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text("Hour +"),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.buttonGreen),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _toggleMinutes,
                icon: const Icon(Icons.access_time_filled_rounded),
                label: Text("Minutes: +15m ($_minute m)"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purplePrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () {
                  HapticUtil.heavy();
                  AudioService.to.playStar();
                  _speakTime();
                },
                icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
                label: const Text("Hear Time Aloud 🗣️", style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  final int hour;
  final int minute;

  _ClockPainter({required this.hour, required this.minute});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Dial background
    final dialPaint = Paint()
      ..color = const Color(0xFF1E1B4B)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, dialPaint);

    // Border
    final borderPaint = Paint()
      ..color = AppColors.lavender
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, borderPaint);

    // Center pin
    final pinPaint = Paint()..color = AppColors.gold;
    canvas.drawCircle(center, 7, pinPaint);

    // Hour Hand
    final hourAngle = ((hour % 12) + (minute / 60.0)) * (2 * pi / 12) - (pi / 2);
    final hourHandLength = radius * 0.52;
    final hourPaint = Paint()
      ..color = AppColors.coral
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(center.dx + cos(hourAngle) * hourHandLength, center.dy + sin(hourAngle) * hourHandLength),
      hourPaint,
    );

    // Minute Hand
    final minuteAngle = (minute / 60.0) * (2 * pi) - (pi / 2);
    final minuteHandLength = radius * 0.75;
    final minutePaint = Paint()
      ..color = AppColors.buttonGreen
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(center.dx + cos(minuteAngle) * minuteHandLength, center.dy + sin(minuteAngle) * minuteHandLength),
      minutePaint,
    );

    // Numbers 12, 3, 6, 9
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    const markers = {'12': -pi / 2, '3': 0.0, '6': pi / 2, '9': pi};
    markers.forEach((numStr, angle) {
      textPainter.text = TextSpan(
        text: numStr,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
      );
      textPainter.layout();
      final offset = Offset(
        center.dx + cos(angle) * (radius - 22) - (textPainter.width / 2),
        center.dy + sin(angle) * (radius - 22) - (textPainter.height / 2),
      );
      textPainter.paint(canvas, offset);
    });
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) =>
      oldDelegate.hour != hour || oldDelegate.minute != minute;
}
