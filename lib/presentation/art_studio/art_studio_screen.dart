import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/artwork_model.dart';
import '../../services/audio_service.dart';
import '../../services/profile_service.dart';
import '../../services/progress_service.dart';

enum ArtTool {
  pencil,
  brush,
  neon,
  eraser,
}

class DrawnStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final ArtTool tool;

  DrawnStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.tool,
  });

  Map<String, dynamic> toJson() => {
    'points': points.map((p) => {'x': p.dx, 'y': p.dy}).toList(),
    'color': color.value,
    'width': strokeWidth,
    'tool': tool.name,
  };

  factory DrawnStroke.fromJson(Map<dynamic, dynamic> json) {
    final rawPts = (json['points'] as List<dynamic>?) ?? [];
    final pts = rawPts.map((p) => Offset((p['x'] as num).toDouble(), (p['y'] as num).toDouble())).toList();
    return DrawnStroke(
      points: pts,
      color: Color((json['color'] as num?)?.toInt() ?? 0xFFFFFFFF),
      strokeWidth: (json['width'] as num?)?.toDouble() ?? 4.0,
      tool: ArtTool.values.firstWhere(
        (t) => t.name == (json['tool'] as String?),
        orElse: () => ArtTool.pencil,
      ),
    );
  }
}

class ArtStudioScreen extends StatefulWidget {
  const ArtStudioScreen({Key? key}) : super(key: key);

  @override
  State<ArtStudioScreen> createState() => _ArtStudioScreenState();
}

class _ArtStudioScreenState extends State<ArtStudioScreen> {
  final List<DrawnStroke> _strokes = [];
  final List<DrawnStroke> _undoneStrokes = [];

  ArtTool _selectedTool = ArtTool.brush;
  Color _selectedColor = AppColors.coral;
  double _strokeWidth = 6.0;

  final List<Color> _palette = const [
    AppColors.coral,
    AppColors.gold,
    AppColors.buttonGreen,
    Color(0xFF06B6D4),
    AppColors.lavender,
    AppColors.pastelPink,
    Colors.white,
    Colors.black,
  ];

  void _undo() {
    if (_strokes.isNotEmpty) {
      HapticUtil.selection();
      setState(() {
        _undoneStrokes.add(_strokes.removeLast());
      });
    }
  }

  void _redo() {
    if (_undoneStrokes.isNotEmpty) {
      HapticUtil.selection();
      setState(() {
        _strokes.add(_undoneStrokes.removeLast());
      });
    }
  }

  void _clear() {
    HapticUtil.heavy();
    setState(() {
      _strokes.clear();
      _undoneStrokes.clear();
    });
  }

  Future<void> _saveArtwork() async {
    if (_strokes.isEmpty) {
      Get.rawSnackbar(message: "Draw something first to save! 🎨");
      return;
    }

    HapticUtil.heavy();
    AudioService.to.playBadgeUnlock();

    final profileId = ProfileService.to.activeProfile?.id ?? 'default';
    final strokesJson = jsonEncode(_strokes.map((s) => s.toJson()).toList());
    final newId = 'art_${DateTime.now().millisecondsSinceEpoch}';

    final artwork = ArtworkModel(
      id: newId,
      profileId: profileId,
      title: "My Masterpiece #${DateTime.now().minute}",
      strokesJson: strokesJson,
      createdAt: DateTime.now(),
    );

    final box = Hive.box('art_gallery');
    final List list = box.get('gallery_$profileId', defaultValue: <dynamic>[]) as List;
    list.add(artwork.toJson());
    await box.put('gallery_$profileId', list);

    ProgressService.to.addStar();
    ProgressService.to.addXP(25);

    Get.rawSnackbar(
      titleText: const Text("Masterpiece Saved! 🖼️", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      messageText: const Text("Saved in your Art Gallery! +1 Star Earned!", style: TextStyle(color: Colors.white70)),
      backgroundColor: AppColors.buttonGreen,
      borderRadius: 16,
      margin: const EdgeInsets.all(12),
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
        titleSpacing: 0,
        title: Text(
          "Art Studio 🎨",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 18),
        ),
        actions: [
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(Icons.undo_rounded, color: AppColors.textSecondary, size: 22),
            onPressed: _undo,
            tooltip: 'Undo',
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(Icons.redo_rounded, color: AppColors.textSecondary, size: 22),
            onPressed: _redo,
            tooltip: 'Redo',
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.coral, size: 22),
            onPressed: _clear,
            tooltip: 'Clear',
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(Icons.save_rounded, color: AppColors.buttonGreen, size: 22),
            onPressed: _saveArtwork,
            tooltip: 'Save Artwork',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Drawing Canvas
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _undoneStrokes.clear();
                      _strokes.add(DrawnStroke(
                        points: [details.localPosition],
                        color: _selectedTool == ArtTool.eraser ? Colors.white : _selectedColor,
                        strokeWidth: _selectedTool == ArtTool.eraser ? 20.0 : _strokeWidth,
                        tool: _selectedTool,
                      ));
                    });
                  },
                  onPanUpdate: (details) {
                    setState(() {
                      _strokes.last.points.add(details.localPosition);
                    });
                  },
                  child: CustomPaint(
                    painter: _CanvasPainter(strokes: _strokes),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),

            // Color Palette
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: _palette.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final color = _palette[index];
                  final isSelected = color == _selectedColor && _selectedTool != ArtTool.eraser;

                  return GestureDetector(
                    onTap: () {
                      HapticUtil.selection();
                      setState(() {
                        _selectedColor = color;
                        if (_selectedTool == ArtTool.eraser) _selectedTool = ArtTool.brush;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? AppColors.purplePrimary : AppColors.borderLight,
                          width: isSelected ? 3.0 : 1.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.purplePrimary.withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Tool Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              margin: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(child: _buildToolButton("✏️", "Pencil", ArtTool.pencil, 3.0)),
                  const SizedBox(width: 4),
                  Expanded(child: _buildToolButton("🖌️", "Brush", ArtTool.brush, 8.0)),
                  const SizedBox(width: 4),
                  Expanded(child: _buildToolButton("⚡", "Neon", ArtTool.neon, 12.0)),
                  const SizedBox(width: 4),
                  Expanded(child: _buildToolButton("🧽", "Eraser", ArtTool.eraser, 20.0)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolButton(String emoji, String label, ArtTool tool, double width) {
    final isSelected = _selectedTool == tool;

    return GestureDetector(
      onTap: () {
        HapticUtil.selection();
        setState(() {
          _selectedTool = tool;
          _strokeWidth = width;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.purplePrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            if (isSelected) const SizedBox(width: 4),
            if (isSelected)
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CanvasPainter extends CustomPainter {
  final List<DrawnStroke> strokes;

  _CanvasPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.tool == ArtTool.neon) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);
      }

      if (stroke.points.length > 1) {
        for (int i = 0; i < stroke.points.length - 1; i++) {
          canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
        }
      } else if (stroke.points.isNotEmpty) {
        canvas.drawCircle(stroke.points.first, stroke.strokeWidth / 2, paint..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) => true;
}
