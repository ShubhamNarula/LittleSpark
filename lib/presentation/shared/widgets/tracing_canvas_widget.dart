import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/models/tracing_stroke_model.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../data/datasources/phonics_data.dart';

class TracingCanvasWidget extends StatefulWidget {
  final String character;
  final String title;
  final Color primaryColor;
  final VoidCallback onCompleted;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const TracingCanvasWidget({
    Key? key,
    required this.character,
    required this.title,
    this.primaryColor = AppColors.lavender,
    required this.onCompleted,
    this.onNext,
    this.onPrevious,
  }) : super(key: key);

  @override
  State<TracingCanvasWidget> createState() => _TracingCanvasWidgetState();
}

class _TracingCanvasWidgetState extends State<TracingCanvasWidget>
    with TickerProviderStateMixin {
  LetterTracingConfig? _config;
  int _currentStrokeIndex = 0;
  final List<List<Offset>> _userDrawnStrokes = [];
  final Map<int, Set<int>> _strokeCoveredIndices = {};

  bool _isComplete = false;
  bool _rewardGranted = false;
  bool _showLockHint = false;

  late ConfettiController _confettiController;
  late AnimationController _guidanceAnimController;
  late AnimationController _startPulseController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));

    _guidanceAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _startPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _speakInstructions();
  }

  void _speakInstructions() {
    Future.delayed(const Duration(milliseconds: 400), () {
      KidVoiceService.to.speak("Let's trace ${widget.character}!");
    });
  }

  @override
  void didUpdateWidget(covariant TracingCanvasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.character != widget.character) {
      _resetCanvas();
      _speakInstructions();
    }
  }

  void _resetCanvas() {
    setState(() {
      _currentStrokeIndex = 0;
      _userDrawnStrokes.clear();
      _strokeCoveredIndices.clear();
      _isComplete = false;
      _rewardGranted = false;
      _showLockHint = false;
      _config = null;
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _guidanceAnimController.dispose();
    _startPulseController.dispose();
    super.dispose();
  }

  bool _isNearActiveStroke(Offset p) {
    if (_config == null || _currentStrokeIndex >= _config!.strokes.length) return false;
    final activeStroke = _config!.strokes[_currentStrokeIndex];
    const double maxAllowedDistance = 44.0;
    for (final pt in activeStroke.points) {
      if ((pt - p).distance <= maxAllowedDistance) {
        return true;
      }
    }
    return false;
  }

  void _handlePanStart(DragStartDetails details) {
    if (_isComplete || _config == null) return;

    // Strict sequential enforcement: only allow touch starting on/near the active stroke
    if (!_isNearActiveStroke(details.localPosition)) {
      HapticUtil.selection();
      final strokeNum = _currentStrokeIndex + 1;
      KidVoiceService.to.speak("Start at stroke $strokeNum ⭐");
      return;
    }

    HapticUtil.light();
    setState(() {
      _userDrawnStrokes.add([details.localPosition]);
    });
    _processActiveStrokeTouch(details.localPosition);
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_isComplete || _config == null) return;
    if (_userDrawnStrokes.isEmpty) return;

    if (_isNearActiveStroke(details.localPosition)) {
      setState(() {
        _userDrawnStrokes.last.add(details.localPosition);
      });
      _processActiveStrokeTouch(details.localPosition);
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_isComplete || _config == null) return;
    _validateStrokeCompletion();
  }

  void _processActiveStrokeTouch(Offset p) {
    if (_config == null || _currentStrokeIndex >= _config!.strokes.length) return;

    final activeStroke = _config!.strokes[_currentStrokeIndex];
    _strokeCoveredIndices.putIfAbsent(_currentStrokeIndex, () => <int>{});
    final coveredSet = _strokeCoveredIndices[_currentStrokeIndex]!;

    const double tolerance = 28.0;

    for (int i = 0; i < activeStroke.points.length; i++) {
      final strokePt = activeStroke.points[i];
      if ((strokePt - p).distance <= tolerance) {
        coveredSet.add(i);
      }
    }

    _validateStrokeCompletion();
  }

  void _validateStrokeCompletion() {
    if (_config == null || _currentStrokeIndex >= _config!.strokes.length || _isComplete) return;

    final activeStroke = _config!.strokes[_currentStrokeIndex];
    final coveredSet = _strokeCoveredIndices[_currentStrokeIndex] ?? <int>{};
    final totalPoints = activeStroke.points.length;
    if (totalPoints == 0) return;

    final coverage = coveredSet.length / totalPoints;

    if (coverage >= activeStroke.minimumProgress) {
      HapticUtil.medium();
      AudioService.to.playTap();

      final nextStrokeIndex = _currentStrokeIndex + 1;

      if (nextStrokeIndex < _config!.strokes.length) {
        setState(() {
          _currentStrokeIndex = nextStrokeIndex;
        });
        _guidanceAnimController.forward(from: 0.0);
        final strokeNum = nextStrokeIndex + 1;
        KidVoiceService.to.speak("Great! Now trace line $strokeNum.");
      } else {
        _triggerAllStrokesCompleted();
      }
    }
  }

  void _triggerAllStrokesCompleted() {
    if (_isComplete || _rewardGranted) return;

    setState(() {
      _isComplete = true;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      HapticUtil.heavy();
      AudioService.to.playStar();
      _confettiController.play();
      KidVoiceService.to.speak("Wonderful! You traced ${widget.character}!");

      if (!_rewardGranted) {
        _rewardGranted = true;
        widget.onCompleted();
      }
    });
  }

  void _initStrokeConfig(Size size) {
    if (_config != null) return;
    final strokes = StrokePathGenerator.generateStrokes(widget.character, size);
    _config = LetterTracingConfig(
      character: widget.character,
      strokes: strokes,
      guidanceDurationSeconds: 3.0,
    );
  }

  double _calculateOverallProgress() {
    if (_config == null || _config!.strokes.isEmpty) return 0.0;
    int totalPts = 0;
    int coveredPts = 0;
    for (int s = 0; s < _config!.strokes.length; s++) {
      totalPts += _config!.strokes[s].points.length;
      coveredPts += _strokeCoveredIndices[s]?.length ?? 0;
    }
    return totalPts > 0 ? (coveredPts / totalPts).clamp(0.0, 1.0) : 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final canvasSize = min(MediaQuery.of(context).size.width * 0.85, 360.0);
    final progress = _isComplete ? 1.0 : _calculateOverallProgress();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title & Progress
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                decoration: BoxDecoration(
                  color: widget.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: widget.primaryColor.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Text("✨", style: TextStyle(fontSize: 14.0)),
                    const SizedBox(width: 4.0),
                    Text(
                      "${(progress * 100).toInt()}%",
                      style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12.0),

        // Interactive Tracing Box
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: canvasSize,
              height: canvasSize,
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(32.0),
                border: Border.all(
                  color: _isComplete ? AppColors.mint : widget.primaryColor.withOpacity(0.4),
                  width: 3.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.primaryColor.withOpacity(0.2),
                    blurRadius: 20.0,
                    spreadRadius: 2.0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(29.0),
                child: GestureDetector(
                  onPanStart: _handlePanStart,
                  onPanUpdate: _handlePanUpdate,
                  onPanEnd: _handlePanEnd,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = Size(constraints.maxWidth, constraints.maxHeight);
                      _initStrokeConfig(size);

                      return AnimatedBuilder(
                        animation: Listenable.merge([_guidanceAnimController, _startPulseController]),
                        builder: (context, child) {
                          return CustomPaint(
                            size: size,
                            painter: _TracingEnginePainter(
                              config: _config,
                              currentStrokeIndex: _currentStrokeIndex,
                              userDrawnStrokes: _userDrawnStrokes,
                              strokeCoveredIndices: _strokeCoveredIndices,
                              guidanceAnimValue: _guidanceAnimController.value,
                              startPulseValue: _startPulseController.value,
                              isComplete: _isComplete,
                              primaryColor: widget.primaryColor,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            // Confetti
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 30,
              gravity: 0.2,
              colors: const [
                AppColors.gold,
                AppColors.mint,
                AppColors.coral,
                AppColors.skyBlue,
                AppColors.lavender,
              ],
            ),

            // Completion Banner
            if (_isComplete)
              Positioned(
                bottom: 20.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20.0),
                    boxShadow: const [
                      BoxShadow(color: Colors.black45, blurRadius: 10.0, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("🌟", style: TextStyle(fontSize: 22.0)),
                      const SizedBox(width: 8.0),
                      Text(
                        "Well Done! +20 XP",
                        style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.bgDark, fontSize: 16.0),
                      ),
                    ],
                  ),
                ),
              ),

            // Locked Notice Banner (shown when student tries to skip without completing)
            if (_showLockHint && !_isComplete)
              Positioned(
                top: 18.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(20.0),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 10.0, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("🔒 ", style: TextStyle(fontSize: 14.0)),
                      Text(
                        "Please trace completely to unlock Next! ✍️",
                        style: AppTextStyles.bodySmallBold.copyWith(color: Colors.white, fontSize: 12.0),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20.0),

        // Controls: Clear, Prev, Hear, Next (Strictly locked until perfect completion)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (widget.onPrevious != null)
                IconButton.filledTonal(
                  onPressed: widget.onPrevious,
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.white12),
                ),
              ElevatedButton.icon(
                onPressed: _resetCanvas,
                icon: const Icon(Icons.refresh_rounded, size: 18.0),
                label: const Text("Clear"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white12,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  HapticUtil.light();
                  AudioService.to.playTap();
                  final phonics = PhonicsData.getByLetter(widget.character);
                  if (phonics != null) {
                    KidVoiceService.to.speakPhonics(phonics.letter, phonics.word);
                  } else {
                    KidVoiceService.to.speak("${widget.title}.");
                  }
                },
                icon: const Icon(Icons.volume_up_rounded, size: 18.0),
                label: const Text("Hear"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryColor.withValues(alpha: 0.3),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                ),
              ),
              if (widget.onNext != null)
                GestureDetector(
                  onTap: () {
                    if (!_isComplete) {
                      HapticUtil.heavy();
                      AudioService.to.playTap();
                      KidVoiceService.to.speak("Please finish tracing ${widget.character} first! ✍️⭐");
                      _guidanceAnimController.forward(from: 0.0);
                      setState(() => _showLockHint = true);
                      Future.delayed(const Duration(seconds: 3), () {
                        if (mounted) setState(() => _showLockHint = false);
                      });
                      return;
                    }

                    HapticUtil.medium();
                    AudioService.to.playTap();
                    widget.onNext?.call();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      gradient: _isComplete
                          ? const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF34D399)],
                            )
                          : null,
                      color: _isComplete ? null : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: _isComplete ? Colors.white : Colors.white.withValues(alpha: 0.25),
                        width: 1.2,
                      ),
                      boxShadow: _isComplete
                          ? const [
                              BoxShadow(
                                color: Color(0x6610B981),
                                blurRadius: 12.0,
                                offset: Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isComplete ? Icons.arrow_forward_rounded : Icons.lock_rounded,
                          size: 18.0,
                          color: _isComplete ? Colors.white : Colors.white54,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          _isComplete ? "Next ➜" : "Next",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 14.0,
                            color: _isComplete ? Colors.white : Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TracingEnginePainter extends CustomPainter {
  final LetterTracingConfig? config;
  final int currentStrokeIndex;
  final List<List<Offset>> userDrawnStrokes;
  final Map<int, Set<int>> strokeCoveredIndices;
  final double guidanceAnimValue;
  final double startPulseValue;
  final bool isComplete;
  final Color primaryColor;

  _TracingEnginePainter({
    required this.config,
    required this.currentStrokeIndex,
    required this.userDrawnStrokes,
    required this.strokeCoveredIndices,
    required this.guidanceAnimValue,
    required this.startPulseValue,
    required this.isComplete,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (config == null || config!.strokes.isEmpty) return;

    // 1. Draw Background Translucent Tracks for all strokes
    final bgTrackPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.12)
      ..strokeWidth = 28.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in config!.strokes) {
      if (stroke.points.length < 2) continue;
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (int i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, bgTrackPaint);
    }

    // 2. Draw Dashed Guide Markers along all strokes
    for (int s = 0; s < config!.strokes.length; s++) {
      final stroke = config!.strokes[s];
      final isPastCompletedStroke = s < currentStrokeIndex || isComplete;
      final isActiveStroke = s == currentStrokeIndex && !isComplete;
      final coveredSet = strokeCoveredIndices[s] ?? <int>{};

      for (int i = 0; i < stroke.points.length; i++) {
        final pt = stroke.points[i];
        final isPointCovered = coveredSet.contains(i) || isPastCompletedStroke;

        if (isPastCompletedStroke) {
          final dotPaint = Paint()..color = AppColors.mint.withOpacity(0.7);
          canvas.drawCircle(pt, 3.5, dotPaint);
        } else if (isActiveStroke) {
          if (isPointCovered) {
            final coveredDotPaint = Paint()..color = AppColors.mint;
            canvas.drawCircle(pt, 4.5, coveredDotPaint);
          } else {
            final waitingDotPaint = Paint()..color = primaryColor.withOpacity(0.6);
            canvas.drawCircle(pt, 3.5, waitingDotPaint);
            canvas.drawCircle(pt, 1.5, Paint()..color = Colors.white.withOpacity(0.9));
          }
        } else {
          final futureDotPaint = Paint()..color = primaryColor.withValues(alpha: 0.25);
          canvas.drawCircle(pt, 2.5, futureDotPaint);
        }
      }
    }

    // 3. Highlight ACTIVE Stroke ONLY (Subtle Start Pulse - No Numbers)
    if (!isComplete && currentStrokeIndex < config!.strokes.length) {
      final activeStroke = config!.strokes[currentStrokeIndex];
      if (activeStroke.points.isNotEmpty) {
        final startPt = activeStroke.startPoint;

        final pulseRadius = 12.0 + (startPulseValue * 5.0);
        final pulseGlowPaint = Paint()
          ..color = AppColors.gold.withOpacity(0.35 * (1.0 - startPulseValue * 0.4))
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
        canvas.drawCircle(startPt, pulseRadius, pulseGlowPaint);

        final startCenterPaint = Paint()..color = AppColors.gold;
        canvas.drawCircle(startPt, 8.0, startCenterPaint);
        canvas.drawCircle(startPt, 4.0, Paint()..color = Colors.white);

        // 4. Slow, Smooth Guidance Dot along Active Stroke
        final totalStrokePts = activeStroke.points.length;
        if (totalStrokePts > 1) {
          final guideIdx = (guidanceAnimValue * (totalStrokePts - 1)).clamp(0, totalStrokePts - 1).toInt();
          final guidePos = activeStroke.points[guideIdx];

          final guideGlowPaint = Paint()
            ..color = AppColors.gold.withOpacity(0.75)
            ..style = PaintingStyle.fill
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);
          canvas.drawCircle(guidePos, 14.0, guideGlowPaint);

          final guideCenterPaint = Paint()..color = Colors.white;
          canvas.drawCircle(guidePos, 5.5, guideCenterPaint);
        }
      }
    }

    // 5. Draw User's Actual Traced Finger Strokes
    if (userDrawnStrokes.isNotEmpty) {
      final strokeColor = isComplete ? AppColors.mint : primaryColor;

      final strokePaint = Paint()
        ..color = strokeColor
        ..strokeWidth = 20.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final glowPaint = Paint()
        ..color = strokeColor.withOpacity(0.45)
        ..strokeWidth = 28.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

      for (final stroke in userDrawnStrokes) {
        if (stroke.isEmpty) continue;
        if (stroke.length == 1) {
          canvas.drawCircle(stroke.first, 10.0, strokePaint);
          continue;
        }

        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }

        canvas.drawPath(path, glowPaint);
        canvas.drawPath(path, strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracingEnginePainter oldDelegate) {
    return true;
  }
}

/// Helper generating exact educational tracing stroke segments for Letters (A-Z, a-z) and Numbers
class StrokePathGenerator {
  static List<TracingStroke> generateStrokes(String char, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final top = h * 0.18;
    final bottom = h * 0.82;
    final left = w * 0.22;
    final right = w * 0.78;
    final midY = cy;

    // Handle Lowercase letters
    if (char.length == 1 && char.toLowerCase() == char && char.toUpperCase() != char) {
      switch (char) {
        case 'a':
          return [
            // Stroke 0: Circle/Round belly on the left (starting at top right, curving around left to bottom right)
            TracingStroke(
              id: 0,
              points: _arc(
                Offset(cx + (w * 0.12), midY - (h * 0.04)),
                Offset(cx + (w * 0.12), bottom),
                Offset(left - (w * 0.05), midY + (h * 0.12)),
                28,
              ),
              minimumProgress: 0.85,
            ),
            // Stroke 1: Straight vertical stem on the right
            TracingStroke(
              id: 1,
              points: _line(
                Offset(cx + (w * 0.12), midY - (h * 0.04)),
                Offset(cx + (w * 0.12), bottom),
                18,
              ),
              minimumProgress: 0.85,
            ),
          ];

        case 'b':
          return [
            TracingStroke(
              id: 0,
              points: _line(Offset(left, top), Offset(left, bottom), 24),
              minimumProgress: 0.85,
            ),
            TracingStroke(
              id: 1,
              points: _arc(
                Offset(left, midY - (h * 0.04)),
                Offset(left, bottom),
                Offset(cx + (w * 0.18), midY + (h * 0.12)),
                24,
              ),
              minimumProgress: 0.85,
            ),
          ];

        case 'c':
          return [
            TracingStroke(
              id: 0,
              points: _arc(
                Offset(right - (w * 0.05), midY - (h * 0.04)),
                Offset(right - (w * 0.05), bottom),
                Offset(left - (w * 0.02), midY + (h * 0.10)),
                30,
              ),
              minimumProgress: 0.85,
            ),
          ];

        case 'd':
          return [
            TracingStroke(
              id: 0,
              points: _arc(
                Offset(cx + (w * 0.10), midY - (h * 0.04)),
                Offset(cx + (w * 0.10), bottom),
                Offset(left - (w * 0.05), midY + (h * 0.12)),
                24,
              ),
              minimumProgress: 0.85,
            ),
            TracingStroke(
              id: 1,
              points: _line(Offset(cx + (w * 0.10), top), Offset(cx + (w * 0.10), bottom), 24),
              minimumProgress: 0.85,
            ),
          ];

        case 'e':
          return [
            TracingStroke(
              id: 0,
              points: _line(
                Offset(left, midY + (h * 0.06)),
                Offset(right - (w * 0.05), midY + (h * 0.06)),
                16,
              ),
              minimumProgress: 0.85,
            ),
            TracingStroke(
              id: 1,
              points: _arc(
                Offset(right - (w * 0.05), midY + (h * 0.06)),
                Offset(right - (w * 0.05), bottom),
                Offset(left - (w * 0.02), midY - (h * 0.08)),
                26,
              ),
              minimumProgress: 0.85,
            ),
          ];

        case 'f':
          return [
            TracingStroke(
              id: 0,
              points: [
                ..._arc(Offset(right - (w * 0.05), top + (h * 0.04)), Offset(cx, top + (h * 0.12)), Offset(cx, top), 12),
                ..._line(Offset(cx, top + (h * 0.12)), Offset(cx, bottom), 20),
              ],
              minimumProgress: 0.85,
            ),
            TracingStroke(
              id: 1,
              points: _line(Offset(cx - (w * 0.15), midY - (h * 0.06)), Offset(cx + (w * 0.15), midY - (h * 0.06)), 14),
              minimumProgress: 0.85,
            ),
          ];

        case 'g':
          return [
            TracingStroke(
              id: 0,
              points: _arc(Offset(cx + (w * 0.12), midY - (h * 0.04)), Offset(cx + (w * 0.12), midY + (h * 0.20)), Offset(left - (w * 0.05), midY + (h * 0.08)), 24),
              minimumProgress: 0.85,
            ),
            TracingStroke(
              id: 1,
              points: [
                ..._line(Offset(cx + (w * 0.12), midY - (h * 0.04)), Offset(cx + (w * 0.12), bottom), 16),
                ..._arc(Offset(cx + (w * 0.12), bottom), Offset(left, bottom + (h * 0.04)), Offset(cx, bottom + (h * 0.08)), 14),
              ],
              minimumProgress: 0.85,
            ),
          ];

        case 'h':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 24), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _arc(Offset(left, midY - (h * 0.04)), Offset(right - (w * 0.08), bottom), Offset(cx, midY - (h * 0.08)), 20), minimumProgress: 0.85),
          ];

        case 'i':
          return [
            TracingStroke(id: 0, points: _line(Offset(cx, midY - (h * 0.04)), Offset(cx, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 1, points: [Offset(cx, midY - (h * 0.14))], minimumProgress: 0.85),
          ];

        case 'j':
          return [
            TracingStroke(
              id: 0,
              points: [
                ..._line(Offset(cx, midY - (h * 0.04)), Offset(cx, bottom), 16),
                ..._arc(Offset(cx, bottom), Offset(left, bottom + (h * 0.04)), Offset(cx - (w * 0.05), bottom + (h * 0.08)), 14),
              ],
              minimumProgress: 0.85,
            ),
            TracingStroke(id: 1, points: [Offset(cx, midY - (h * 0.14))], minimumProgress: 0.85),
          ];

        case 'k':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 24), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(right - (w * 0.08), midY - (h * 0.04)), Offset(left, midY + (h * 0.08)), 14), minimumProgress: 0.85),
            TracingStroke(id: 2, points: _line(Offset(left, midY + (h * 0.08)), Offset(right - (w * 0.05), bottom), 16), minimumProgress: 0.85),
          ];

        case 'l':
          return [
            TracingStroke(id: 0, points: _line(Offset(cx, top), Offset(cx, bottom), 24), minimumProgress: 0.85),
          ];

        case 'm':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(left, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _arc(Offset(left, midY - (h * 0.04)), Offset(cx, bottom), Offset(left + (cx - left)/2, midY - (h * 0.08)), 16), minimumProgress: 0.85),
            TracingStroke(id: 2, points: _arc(Offset(cx, midY - (h * 0.04)), Offset(right, bottom), Offset(cx + (right - cx)/2, midY - (h * 0.08)), 16), minimumProgress: 0.85),
          ];

        case 'n':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(left, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _arc(Offset(left, midY - (h * 0.04)), Offset(right, bottom), Offset(cx, midY - (h * 0.08)), 20), minimumProgress: 0.85),
          ];

        case 'o':
          return [
            TracingStroke(id: 0, points: _ellipse(cx, midY + (h * 0.08), (right - left) / 2.4, (bottom - midY) / 1.8, 32), minimumProgress: 0.85),
          ];

        case 'p':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(left, bottom + (h * 0.10)), 22), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _arc(Offset(left, midY - (h * 0.04)), Offset(left, bottom), Offset(right - (w * 0.05), midY + (h * 0.10)), 22), minimumProgress: 0.85),
          ];

        case 'q':
          return [
            TracingStroke(id: 0, points: _arc(Offset(right - (w * 0.08), midY - (h * 0.04)), Offset(right - (w * 0.08), bottom), Offset(left, midY + (h * 0.10)), 22), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(right - (w * 0.08), midY - (h * 0.04)), Offset(right - (w * 0.08), bottom + (h * 0.10)), 22), minimumProgress: 0.85),
          ];

        case 'r':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(left, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _arc(Offset(left, midY - (h * 0.02)), Offset(right - (w * 0.10), midY + (h * 0.02)), Offset(cx - (w * 0.02), midY - (h * 0.08)), 14), minimumProgress: 0.85),
          ];

        case 's':
          return [
            TracingStroke(
              id: 0,
              points: [
                ..._arc(Offset(right - (w * 0.08), midY - (h * 0.02)), Offset(cx, midY + (h * 0.06)), Offset(left, midY - (h * 0.04)), 16),
                ..._arc(Offset(cx, midY + (h * 0.06)), Offset(left, bottom - (h * 0.02)), Offset(right, bottom - (h * 0.04)), 16),
              ],
              minimumProgress: 0.85,
            ),
          ];

        case 't':
          return [
            TracingStroke(
              id: 0,
              points: [
                ..._line(Offset(cx, top + (h * 0.04)), Offset(cx, bottom - (h * 0.06)), 18),
                ..._arc(Offset(cx, bottom - (h * 0.06)), Offset(cx + (w * 0.12), bottom), Offset(cx, bottom), 10),
              ],
              minimumProgress: 0.85,
            ),
            TracingStroke(id: 1, points: _line(Offset(cx - (w * 0.14), midY - (h * 0.04)), Offset(cx + (w * 0.14), midY - (h * 0.04)), 12), minimumProgress: 0.85),
          ];

        case 'u':
          return [
            TracingStroke(
              id: 0,
              points: [
                ..._line(Offset(left, midY - (h * 0.04)), Offset(left, bottom - (h * 0.08)), 14),
                ..._arc(Offset(left, bottom - (h * 0.08)), Offset(right, bottom - (h * 0.08)), Offset(cx, bottom), 14),
              ],
              minimumProgress: 0.85,
            ),
            TracingStroke(id: 1, points: _line(Offset(right, midY - (h * 0.04)), Offset(right, bottom), 16), minimumProgress: 0.85),
          ];

        case 'v':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(cx, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(cx, bottom), Offset(right, midY - (h * 0.04)), 18), minimumProgress: 0.85),
          ];

        case 'w':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(left + (w * 0.12), bottom), 14), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(left + (w * 0.12), bottom), Offset(cx, midY + (h * 0.04)), 12), minimumProgress: 0.85),
            TracingStroke(id: 2, points: _line(Offset(cx, midY + (h * 0.04)), Offset(right - (w * 0.12), bottom), 12), minimumProgress: 0.85),
            TracingStroke(id: 3, points: _line(Offset(right - (w * 0.12), bottom), Offset(right, midY - (h * 0.04)), 14), minimumProgress: 0.85),
          ];

        case 'x':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(right, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(right, midY - (h * 0.04)), Offset(left, bottom), 18), minimumProgress: 0.85),
          ];

        case 'y':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(cx, midY + (h * 0.14)), 16), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(right, midY - (h * 0.04)), Offset(left - (w * 0.04), bottom + (h * 0.08)), 22), minimumProgress: 0.85),
          ];

        case 'z':
          return [
            TracingStroke(id: 0, points: _line(Offset(left, midY - (h * 0.04)), Offset(right, midY - (h * 0.04)), 14), minimumProgress: 0.85),
            TracingStroke(id: 1, points: _line(Offset(right, midY - (h * 0.04)), Offset(left, bottom), 18), minimumProgress: 0.85),
            TracingStroke(id: 2, points: _line(Offset(left, bottom), Offset(right, bottom), 14), minimumProgress: 0.85),
          ];
      }
    }

    // Multi-digit numbers handling (e.g. "10", "15", "20")
    if (int.tryParse(char) != null && char.length >= 2) {
      final strokes = <TracingStroke>[];
      final digitCount = char.length;
      final digitWidth = w / digitCount;
      int currentId = 0;

      for (int i = 0; i < digitCount; i++) {
        final digit = char[i];
        final digitRect = Rect.fromLTWH(i * digitWidth, 0, digitWidth, h);
        final digitStrokes = _generateDigitInRect(digit, digitRect, currentId);
        strokes.addAll(digitStrokes);
        currentId += digitStrokes.length;
      }
      return strokes;
    }

    // Single digit number handling ("0" to "9")
    if (int.tryParse(char) != null && char.length == 1) {
      final fullRect = Rect.fromLTWH(0, 0, w, h);
      return _generateDigitInRect(char, fullRect, 0);
    }

    // Uppercase letters (A-Z)
    final upper = char.toUpperCase();

    switch (upper) {
      case 'A':
        return [
          // Stroke 0: Top Apex down to Bottom-Left
          TracingStroke(
            id: 0,
            points: _line(Offset(cx, top), Offset(left, bottom), 24),
            minimumProgress: 0.85,
          ),
          // Stroke 1: Top Apex down to Bottom-Right
          TracingStroke(
            id: 1,
            points: _line(Offset(cx, top), Offset(right, bottom), 24),
            minimumProgress: 0.85,
          ),
          // Stroke 2: Crossbar Left to Right
          TracingStroke(
            id: 2,
            points: _line(
              Offset(cx - (w * 0.18), midY + (h * 0.06)),
              Offset(cx + (w * 0.18), midY + (h * 0.06)),
              16,
            ),
            minimumProgress: 0.85,
          ),
        ];

      case 'B':
        return [
          TracingStroke(
            id: 0,
            points: _line(Offset(left, top), Offset(left, bottom), 22),
            minimumProgress: 0.85,
          ),
          TracingStroke(
            id: 1,
            points: _arc(Offset(left, top), Offset(left, midY), Offset(right - (w * 0.05), top + (midY - top) / 2), 20),
            minimumProgress: 0.85,
          ),
          TracingStroke(
            id: 2,
            points: _arc(Offset(left, midY), Offset(left, bottom), Offset(right, midY + (bottom - midY) / 2), 22),
            minimumProgress: 0.85,
          ),
        ];

      case 'C':
        return [
          TracingStroke(
            id: 0,
            points: _arc(
              Offset(right - (w * 0.05), top + (h * 0.06)),
              Offset(right - (w * 0.05), bottom - (h * 0.06)),
              Offset(left - (w * 0.08), midY),
              36,
            ),
            minimumProgress: 0.85,
          ),
        ];

      case 'D':
        return [
          TracingStroke(
            id: 0,
            points: _line(Offset(left, top), Offset(left, bottom), 22),
            minimumProgress: 0.85,
          ),
          TracingStroke(
            id: 1,
            points: _arc(Offset(left, top), Offset(left, bottom), Offset(right + (w * 0.05), midY), 32),
            minimumProgress: 0.85,
          ),
        ];

      case 'E':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left, top), Offset(right, top), 16), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left, midY), Offset(right - (w * 0.15), midY), 12), minimumProgress: 0.85),
          TracingStroke(id: 3, points: _line(Offset(left, bottom), Offset(right, bottom), 16), minimumProgress: 0.85),
        ];

      case 'F':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left, top), Offset(right, top), 16), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left, midY), Offset(right - (w * 0.15), midY), 12), minimumProgress: 0.85),
        ];

      case 'G':
        return [
          TracingStroke(
            id: 0,
            points: _arc(Offset(right - (w * 0.05), top + (h * 0.06)), Offset(right, midY + (h * 0.08)), Offset(left - (w * 0.08), midY), 32),
            minimumProgress: 0.85,
          ),
          TracingStroke(
            id: 1,
            points: _line(Offset(right, midY + (h * 0.08)), Offset(cx, midY + (h * 0.08)), 14),
            minimumProgress: 0.85,
          ),
        ];

      case 'H':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(right, top), Offset(right, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left, midY), Offset(right, midY), 14), minimumProgress: 0.85),
        ];

      case 'I':
        return [
          TracingStroke(id: 0, points: _line(Offset(cx, top), Offset(cx, bottom), 26), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left + (w * 0.1), top), Offset(right - (w * 0.1), top), 14), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left + (w * 0.1), bottom), Offset(right - (w * 0.1), bottom), 14), minimumProgress: 0.85),
        ];

      case 'J':
        return [
          TracingStroke(id: 0, points: _line(Offset(left + (w * 0.1), top), Offset(right, top), 14), minimumProgress: 0.85),
          TracingStroke(
            id: 1,
            points: [
              ..._line(Offset(cx + (w * 0.1), top), Offset(cx + (w * 0.1), bottom - (h * 0.15)), 16),
              ..._arc(Offset(cx + (w * 0.1), bottom - (h * 0.15)), Offset(left, bottom - (h * 0.15)), Offset(cx - (w * 0.05), bottom + (h * 0.05)), 16),
            ],
            minimumProgress: 0.85,
          ),
        ];

      case 'K':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(right, top), Offset(left, midY), 16), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left, midY), Offset(right, bottom), 16), minimumProgress: 0.85),
        ];

      case 'L':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left, bottom), Offset(right, bottom), 16), minimumProgress: 0.85),
        ];

      case 'M':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, bottom), Offset(left, top), 20), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left, top), Offset(cx, midY + (h * 0.12)), 16), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(cx, midY + (h * 0.12)), Offset(right, top), 16), minimumProgress: 0.85),
          TracingStroke(id: 3, points: _line(Offset(right, top), Offset(right, bottom), 20), minimumProgress: 0.85),
        ];

      case 'N':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, bottom), Offset(left, top), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left, top), Offset(right, bottom), 24), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(right, bottom), Offset(right, top), 22), minimumProgress: 0.85),
        ];

      case 'O':
        return [
          TracingStroke(id: 0, points: _ellipse(cx, cy, (right - left) / 2, (bottom - top) / 2, 40), minimumProgress: 0.85),
        ];

      case 'P':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _arc(Offset(left, top), Offset(left, midY), Offset(right + (w * 0.02), top + (midY - top) / 2), 24), minimumProgress: 0.85),
        ];

      case 'Q':
        return [
          TracingStroke(id: 0, points: _ellipse(cx, cy, (right - left) / 2, (bottom - top) / 2, 38), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(cx, cy + (h * 0.08)), Offset(right, bottom), 14), minimumProgress: 0.85),
        ];

      case 'R':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _arc(Offset(left, top), Offset(left, midY), Offset(right, top + (midY - top) / 2), 20), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left + (w * 0.08), midY), Offset(right, bottom), 16), minimumProgress: 0.85),
        ];

      case 'S':
        return [
          TracingStroke(
            id: 0,
            points: [
              ..._arc(Offset(right - (w * 0.05), top + (h * 0.08)), Offset(cx, midY), Offset(left - (w * 0.02), top + (h * 0.12)), 20),
              ..._arc(Offset(cx, midY), Offset(left + (w * 0.05), bottom - (h * 0.08)), Offset(right + (w * 0.02), bottom - (h * 0.12)), 20),
            ],
            minimumProgress: 0.85,
          ),
        ];

      case 'T':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(right, top), 18), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(cx, top), Offset(cx, bottom), 22), minimumProgress: 0.85),
        ];

      case 'U':
        return [
          TracingStroke(
            id: 0,
            points: [
              ..._line(Offset(left, top), Offset(left, bottom - (h * 0.15)), 16),
              ..._arc(Offset(left, bottom - (h * 0.15)), Offset(right, bottom - (h * 0.15)), Offset(cx, bottom + (h * 0.05)), 18),
              ..._line(Offset(right, bottom - (h * 0.15)), Offset(right, top), 16),
            ],
            minimumProgress: 0.85,
          ),
        ];

      case 'V':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(cx, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(cx, bottom), Offset(right, top), 22), minimumProgress: 0.85),
        ];

      case 'W':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(left + (w * 0.15), bottom), 18), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(left + (w * 0.15), bottom), Offset(cx, midY), 16), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(cx, midY), Offset(right - (w * 0.15), bottom), 16), minimumProgress: 0.85),
          TracingStroke(id: 3, points: _line(Offset(right - (w * 0.15), bottom), Offset(right, top), 18), minimumProgress: 0.85),
        ];

      case 'X':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(right, bottom), 22), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(right, top), Offset(left, bottom), 22), minimumProgress: 0.85),
        ];

      case 'Y':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(cx, midY), 18), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(right, top), Offset(cx, midY), 18), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(cx, midY), Offset(cx, bottom), 18), minimumProgress: 0.85),
        ];

      case 'Z':
        return [
          TracingStroke(id: 0, points: _line(Offset(left, top), Offset(right, top), 18), minimumProgress: 0.85),
          TracingStroke(id: 1, points: _line(Offset(right, top), Offset(left, bottom), 24), minimumProgress: 0.85),
          TracingStroke(id: 2, points: _line(Offset(left, bottom), Offset(right, bottom), 18), minimumProgress: 0.85),
        ];

      default:
        return [
          TracingStroke(id: 0, points: _ellipse(cx, cy, (right - left) / 2, (bottom - top) / 2, 36), minimumProgress: 0.85),
        ];
    }
  }

  static List<TracingStroke> _generateDigitInRect(String digit, Rect bounds, int startId) {
    final w = bounds.width;
    final h = bounds.height;
    final left = bounds.left + w * 0.15;
    final right = bounds.right - w * 0.15;
    final top = bounds.top + h * 0.12;
    final bottom = bounds.bottom - h * 0.12;
    final cx = bounds.center.dx;
    final cy = bounds.center.dy;
    final midY = cy;

    switch (digit) {
      case '0':
        return [
          TracingStroke(
            id: startId,
            points: _ellipse(cx, cy, (right - left) / 2.1, (bottom - top) / 2.0, 36),
            minimumProgress: 0.82,
          ),
        ];
      case '1':
        return [
          TracingStroke(
            id: startId,
            points: _line(Offset(cx, top), Offset(cx, bottom), 24),
            minimumProgress: 0.82,
          ),
        ];
      case '2':
        return [
          TracingStroke(
            id: startId,
            points: [
              ..._arc(Offset(left + w * 0.05, top + h * 0.12), Offset(cx, top), Offset(right - w * 0.05, top + h * 0.12), 14),
              ..._line(Offset(right - w * 0.05, top + h * 0.12), Offset(left, bottom), 18),
            ],
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _line(Offset(left, bottom), Offset(right, bottom), 16),
            minimumProgress: 0.82,
          ),
        ];
      case '3':
        return [
          TracingStroke(
            id: startId,
            points: _arc(Offset(left, top + h * 0.06), Offset(cx, midY), Offset(right, top + (midY - top) / 2), 20),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _arc(Offset(cx, midY), Offset(left, bottom - h * 0.06), Offset(right, midY + (bottom - midY) / 2), 22),
            minimumProgress: 0.82,
          ),
        ];
      case '4':
        return [
          TracingStroke(
            id: startId,
            points: _line(Offset(right - w * 0.1, top), Offset(left, midY + h * 0.1), 16),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _line(Offset(left, midY + h * 0.1), Offset(right, midY + h * 0.1), 16),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 2,
            points: _line(Offset(right - w * 0.18, top + h * 0.08), Offset(right - w * 0.18, bottom), 20),
            minimumProgress: 0.82,
          ),
        ];
      case '5':
        return [
          TracingStroke(
            id: startId,
            points: _line(Offset(left + w * 0.08, top), Offset(left + w * 0.08, midY), 14),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _arc(Offset(left + w * 0.08, midY), Offset(left, bottom - h * 0.04), Offset(right + w * 0.08, midY + (bottom - midY) / 2), 22),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 2,
            points: _line(Offset(left + w * 0.08, top), Offset(right - w * 0.05, top), 14),
            minimumProgress: 0.82,
          ),
        ];
      case '6':
        return [
          TracingStroke(
            id: startId,
            points: [
              ..._arc(Offset(right - w * 0.08, top + h * 0.08), Offset(cx, bottom), Offset(left - w * 0.08, midY), 22),
              ..._arc(Offset(cx, bottom), Offset(left, midY), Offset(right + w * 0.06, midY + (bottom - midY) / 2), 20),
            ],
            minimumProgress: 0.82,
          ),
        ];
      case '7':
        return [
          TracingStroke(
            id: startId,
            points: _line(Offset(left, top), Offset(right, top), 16),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _line(Offset(right, top), Offset(cx - w * 0.08, bottom), 22),
            minimumProgress: 0.82,
          ),
        ];
      case '8':
        return [
          TracingStroke(
            id: startId,
            points: _ellipse(cx, top + (midY - top) / 2, (right - left) / 2.5, (midY - top) / 2.1, 24),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _ellipse(cx, midY + (bottom - midY) / 2, (right - left) / 2.2, (bottom - midY) / 2.1, 26),
            minimumProgress: 0.82,
          ),
        ];
      case '9':
        return [
          TracingStroke(
            id: startId,
            points: _ellipse(cx, top + (midY - top) / 2, (right - left) / 2.3, (midY - top) / 2.1, 24),
            minimumProgress: 0.82,
          ),
          TracingStroke(
            id: startId + 1,
            points: _line(Offset(right - w * 0.06, top + (midY - top) / 2), Offset(right - w * 0.06, bottom), 22),
            minimumProgress: 0.82,
          ),
        ];
      default:
        return [
          TracingStroke(
            id: startId,
            points: _ellipse(cx, cy, (right - left) / 2.2, (bottom - top) / 2.0, 32),
            minimumProgress: 0.82,
          ),
        ];
    }
  }

  static List<Offset> _line(Offset p1, Offset p2, int count) {
    final pts = <Offset>[];
    for (int i = 0; i <= count; i++) {
      final t = i / count;
      pts.add(Offset(p1.dx + (p2.dx - p1.dx) * t, p1.dy + (p2.dy - p1.dy) * t));
    }
    return pts;
  }

  static List<Offset> _arc(Offset p1, Offset p2, Offset control, int count) {
    final pts = <Offset>[];
    for (int i = 0; i <= count; i++) {
      final t = i / count;
      final x = (1 - t) * (1 - t) * p1.dx + 2 * (1 - t) * t * control.dx + t * t * p2.dx;
      final y = (1 - t) * (1 - t) * p1.dy + 2 * (1 - t) * t * control.dy + t * t * p2.dy;
      pts.add(Offset(x, y));
    }
    return pts;
  }

  static List<Offset> _ellipse(double cx, double cy, double rx, double ry, int count) {
    final pts = <Offset>[];
    for (int i = 0; i <= count; i++) {
      final angle = -pi / 2 + (i / count) * 2 * pi;
      pts.add(Offset(cx + rx * cos(angle), cy + ry * sin(angle)));
    }
    return pts;
  }
}
