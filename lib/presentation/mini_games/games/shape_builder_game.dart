import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../shared/widgets/game_reward_dialog.dart';
import '../../shared/widgets/gradient_app_bar.dart';
import '../../shared/widgets/magical_living_background.dart';

enum BuilderShape { square, rectangle, triangle, circle, trapezoid, star }

class _BuilderSlot {
  final BuilderShape shape;
  final String label;
  final Color color;
  final Rect normRect; // Normalized 0..1 inside the canvas
  bool isPlaced;

  _BuilderSlot({
    required this.shape,
    required this.label,
    required this.color,
    required this.normRect,
    this.isPlaced = false,
  });
}

/// Bimi Boo Style Interactive CustomPaint Shape Sorter & Scene Assembler.
/// Toddlers drag geometric pieces into dashed silhouettes directly on the scene to build a House, Rocket, Car, Sailboat & Robot!
class ShapeBuilderGame extends StatefulWidget {
  const ShapeBuilderGame({super.key});

  @override
  State<ShapeBuilderGame> createState() => _ShapeBuilderGameState();
}

class _ShapeBuilderGameState extends State<ShapeBuilderGame> {
  final _progress = ProgressService.to;
  final _rand = Random();

  int _currentLevel = 0;
  int _score = 0;
  int _placedCount = 0;
  bool _levelComplete = false;
  BuilderShape? _selectedShapeForTap;

  late List<_BuilderSlot> _slots;
  late List<_BuilderSlot> _pieces;

  static final List<Map<String, dynamic>> _levels = [
    {
      'name': 'Cozy House 🏠',
      'slots': [
        _BuilderSlot(
          shape: BuilderShape.triangle,
          label: 'Triangle Roof',
          color: const Color(0xFFEF4444),
          normRect: const Rect.fromLTWH(0.18, 0.10, 0.64, 0.34),
        ),
        _BuilderSlot(
          shape: BuilderShape.square,
          label: 'Square Wall',
          color: const Color(0xFF3B82F6),
          normRect: const Rect.fromLTWH(0.24, 0.44, 0.52, 0.44),
        ),
        _BuilderSlot(
          shape: BuilderShape.rectangle,
          label: 'Door',
          color: const Color(0xFFF59E0B),
          normRect: const Rect.fromLTWH(0.42, 0.62, 0.16, 0.26),
        ),
      ],
    },
    {
      'name': 'Space Rocket 🚀',
      'slots': [
        _BuilderSlot(
          shape: BuilderShape.triangle,
          label: 'Nose Cone',
          color: const Color(0xFFEF4444),
          normRect: const Rect.fromLTWH(0.35, 0.08, 0.30, 0.25),
        ),
        _BuilderSlot(
          shape: BuilderShape.rectangle,
          label: 'Body',
          color: const Color(0xFF6366F1),
          normRect: const Rect.fromLTWH(0.35, 0.33, 0.30, 0.44),
        ),
        _BuilderSlot(
          shape: BuilderShape.circle,
          label: 'Window',
          color: const Color(0xFF38BDF8),
          normRect: const Rect.fromLTWH(0.42, 0.42, 0.16, 0.16),
        ),
        _BuilderSlot(
          shape: BuilderShape.trapezoid,
          label: 'Booster',
          color: const Color(0xFFF59E0B),
          normRect: const Rect.fromLTWH(0.28, 0.77, 0.44, 0.14),
        ),
      ],
    },
    {
      'name': 'Speedy Car 🚗',
      'slots': [
        _BuilderSlot(
          shape: BuilderShape.trapezoid,
          label: 'Car Roof',
          color: const Color(0xFF38BDF8),
          normRect: const Rect.fromLTWH(0.26, 0.24, 0.48, 0.22),
        ),
        _BuilderSlot(
          shape: BuilderShape.rectangle,
          label: 'Car Body',
          color: const Color(0xFFEF4444),
          normRect: const Rect.fromLTWH(0.12, 0.46, 0.76, 0.22),
        ),
        _BuilderSlot(
          shape: BuilderShape.circle,
          label: 'Wheel',
          color: const Color(0xFF1E293B),
          normRect: const Rect.fromLTWH(0.20, 0.62, 0.20, 0.20),
        ),
        _BuilderSlot(
          shape: BuilderShape.circle,
          label: 'Wheel',
          color: const Color(0xFF1E293B),
          normRect: const Rect.fromLTWH(0.60, 0.62, 0.20, 0.20),
        ),
      ],
    },
    {
      'name': 'Sail Boat ⛵',
      'slots': [
        _BuilderSlot(
          shape: BuilderShape.triangle,
          label: 'Big Sail',
          color: const Color(0xFFEC4899),
          normRect: const Rect.fromLTWH(0.32, 0.14, 0.38, 0.44),
        ),
        _BuilderSlot(
          shape: BuilderShape.trapezoid,
          label: 'Boat Hull',
          color: const Color(0xFF8B5CF6),
          normRect: const Rect.fromLTWH(0.15, 0.62, 0.70, 0.22),
        ),
        _BuilderSlot(
          shape: BuilderShape.star,
          label: 'Shiny Sun',
          color: const Color(0xFFFFD13B),
          normRect: const Rect.fromLTWH(0.10, 0.10, 0.20, 0.20),
        ),
      ],
    },
    {
      'name': 'Happy Robot 🤖',
      'slots': [
        _BuilderSlot(
          shape: BuilderShape.square,
          label: 'Robot Head',
          color: const Color(0xFF10B981),
          normRect: const Rect.fromLTWH(0.34, 0.12, 0.32, 0.26),
        ),
        _BuilderSlot(
          shape: BuilderShape.rectangle,
          label: 'Robot Chest',
          color: const Color(0xFF3B82F6),
          normRect: const Rect.fromLTWH(0.26, 0.42, 0.48, 0.36),
        ),
        _BuilderSlot(
          shape: BuilderShape.star,
          label: 'Power Star',
          color: const Color(0xFFFFD13B),
          normRect: const Rect.fromLTWH(0.41, 0.51, 0.18, 0.18),
        ),
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadLevel(0);
  }

  void _loadLevel(int idx) {
    final rawSlots = _levels[idx]['slots'] as List<_BuilderSlot>;
    _slots = rawSlots
        .map((s) => _BuilderSlot(
              shape: s.shape,
              label: s.label,
              color: s.color,
              normRect: s.normRect,
              isPlaced: false,
            ))
        .toList();

    _pieces = List.from(_slots)..shuffle(_rand);
    _placedCount = 0;
    _levelComplete = false;
    _selectedShapeForTap = null;
    _currentLevel = idx;

    setState(() {});
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        KidVoiceService.to.speak("Let's build a ${_levels[idx]['name']}!");
      }
    });
  }

  void _tryPlace(BuilderShape droppedShape, _BuilderSlot targetSlot) {
    if (targetSlot.isPlaced || _levelComplete) return;

    if (droppedShape == targetSlot.shape) {
      HapticUtil.medium();
      AudioService.to.playStar();
      KidVoiceService.to.speak("${targetSlot.label}!");

      setState(() {
        targetSlot.isPlaced = true;
        final idxToRemove = _pieces.indexWhere((p) => p.shape == droppedShape);
        if (idxToRemove != -1) {
          _pieces.removeAt(idxToRemove);
        }
        _placedCount++;
        _score += 15;
        _selectedShapeForTap = null;
      });

      SkillMasteryService.to.recordAttempt(
        skillId: 'shape_${droppedShape.name}',
        category: 'shapes',
        title: 'Shape: ${targetSlot.label}',
        isCorrect: true,
      );

      if (_placedCount >= _slots.length) {
        _onLevelComplete();
      }
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Find the matching shape outline!");
      setState(() => _selectedShapeForTap = null);
    }
  }

  void _onLevelComplete() {
    setState(() => _levelComplete = true);
    _progress.addCoins(5);
    KidVoiceService.to.speak("Awesome! You built ${_levels[_currentLevel]['name']}!");

    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      if (_currentLevel + 1 < _levels.length) {
        _loadLevel(_currentLevel + 1);
      } else {
        _progress.incrementMiniGamesPlayed();
        _progress.updateGameHighScore('shape_builder', _score);
        _progress.addStar();
        _progress.addXP(30);
        GameRewardDialog.show(
          context,
          title: "Master Builder! 🏆",
          subtitle: "You assembled all 5 shape scenes!",
          emoji: "🚀",
          coinsEarned: 20,
          starsEarned: 1,
          onPlayAgain: () {
            _score = 0;
            _loadLevel(0);
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final levelTitle = _levels[_currentLevel]['name'] as String;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Column(
          children: [
            GradientAppBar(
              title: "Shape Builder 📐",
              gradient: AppColors.skyGradient,
              showLeading: true,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  "${_currentLevel + 1}/${_levels.length}",
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),

            // Goal Card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.clayShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Build: $levelTitle",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "⭐ $_score",
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 16,
                      color: AppColors.yellowAccent,
                    ),
                  ),
                ],
              ),
            ),

            // Interactive CustomPaint Silhouette Canvas
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _levelComplete ? AppColors.mint : AppColors.cardBorder,
                    width: _levelComplete ? 3.5 : 2,
                  ),
                  boxShadow: AppColors.clayShadow,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;

                    return Stack(
                      children: [
                        // Subtle sky/ground scene accents
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(26),
                            child: Column(
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: Container(color: const Color(0xFFF0F9FF)),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Container(color: const Color(0xFFDCFCE7)),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Interactive DragTarget Slots positioned geometrically
                        ..._slots.map((slot) {
                          final rect = Rect.fromLTWH(
                            slot.normRect.left * w,
                            slot.normRect.top * h,
                            slot.normRect.width * w,
                            slot.normRect.height * h,
                          );

                          return Positioned(
                            left: rect.left,
                            top: rect.top,
                            width: rect.width,
                            height: rect.height,
                            child: DragTarget<BuilderShape>(
                              onWillAcceptWithDetails: (_) => !slot.isPlaced,
                              onAcceptWithDetails: (d) => _tryPlace(d.data, slot),
                              builder: (ctx, candidate, _) {
                                final hovering = candidate.isNotEmpty;
                                return GestureDetector(
                                  onTap: () {
                                    if (_selectedShapeForTap != null && !slot.isPlaced) {
                                      _tryPlace(_selectedShapeForTap!, slot);
                                    }
                                  },
                                  child: CustomPaint(
                                    painter: _GeoShapePainter(
                                      shape: slot.shape,
                                      fillColor: slot.isPlaced
                                          ? slot.color
                                          : hovering
                                              ? slot.color.withValues(alpha: 0.35)
                                              : Colors.black.withValues(alpha: 0.08),
                                      borderColor: slot.isPlaced
                                          ? slot.color
                                          : hovering
                                              ? AppColors.gold
                                              : AppColors.textMuted,
                                      isOutlineOnly: !slot.isPlaced,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),

                        if (_levelComplete)
                          Positioned(
                            bottom: 12,
                            left: 20,
                            right: 20,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.mint,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Text(
                                "🎉 Awesome Build! Next scene...",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'FredokaOne',
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ).animate().scale(begin: const Offset(0.8, 0.8), curve: Curves.elasticOut),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Tray of Geometric Pieces
            SafeArea(
              top: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppColors.clayShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Drag a shape piece into its outline!",
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: _pieces.map((p) => _buildDraggablePiece(p)).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraggablePiece(_BuilderSlot piece) {
    final isSelected = _selectedShapeForTap == piece.shape;
    final widgetChip = GestureDetector(
      onTap: () {
        HapticUtil.light();
        setState(() => _selectedShapeForTap = piece.shape);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 72,
        height: 72,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: piece.color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.gold : piece.color,
            width: isSelected ? 3 : 2,
          ),
        ),
        child: CustomPaint(
          painter: _GeoShapePainter(
            shape: piece.shape,
            fillColor: piece.color,
            borderColor: piece.color,
            isOutlineOnly: false,
          ),
        ),
      ),
    );

    return Draggable<BuilderShape>(
      data: piece.shape,
      onDragStarted: () {
        HapticUtil.light();
        setState(() => _selectedShapeForTap = piece.shape);
      },
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 82,
          height: 82,
          child: CustomPaint(
            painter: _GeoShapePainter(
              shape: piece.shape,
              fillColor: piece.color.withValues(alpha: 0.9),
              borderColor: Colors.white,
              isOutlineOnly: false,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: widgetChip),
      child: widgetChip,
    );
  }
}

class _GeoShapePainter extends CustomPainter {
  final BuilderShape shape;
  final Color fillColor;
  final Color borderColor;
  final bool isOutlineOnly;

  _GeoShapePainter({
    required this.shape,
    required this.fillColor,
    required this.borderColor,
    required this.isOutlineOnly,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPath(size);

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = borderColor
      ..strokeWidth = isOutlineOnly ? 2.8 : 2.0
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, strokePaint);
  }

  Path _buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    switch (shape) {
      case BuilderShape.square:
      case BuilderShape.rectangle:
        path.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(8)));
        break;
      case BuilderShape.circle:
        path.addOval(Rect.fromCircle(center: Offset(w / 2, h / 2), radius: min(w, h) / 2));
        break;
      case BuilderShape.triangle:
        path.moveTo(w / 2, 0);
        path.lineTo(w, h);
        path.lineTo(0, h);
        path.close();
        break;
      case BuilderShape.trapezoid:
        path.moveTo(w * 0.16, 0);
        path.lineTo(w * 0.84, 0);
        path.lineTo(w, h);
        path.lineTo(0, h);
        path.close();
        break;
      case BuilderShape.star:
        final cx = w / 2;
        final cy = h / 2;
        final outer = min(w, h) / 2;
        final inner = outer * 0.45;
        for (int i = 0; i < 10; i++) {
          final r = i.isEven ? outer : inner;
          final angle = -pi / 2 + (i * pi / 5);
          final px = cx + r * cos(angle);
          final py = cy + r * sin(angle);
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        break;
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _GeoShapePainter old) =>
      old.shape != shape || old.fillColor != fillColor || old.isOutlineOnly != isOutlineOnly;
}
