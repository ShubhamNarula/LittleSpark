import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:confetti/confetti.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/artwork_model.dart';
import '../../services/audio_service.dart';
import '../../services/profile_service.dart';
import '../../services/progress_service.dart';

class DrawnLine {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final bool isEraser;

  DrawnLine({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.isEraser = false,
  });

  Map<String, dynamic> toJson() => {
        'points': points.map((p) => {'x': p.dx, 'y': p.dy}).toList(),
        'color': color.value,
        'width': strokeWidth,
        'isEraser': isEraser,
      };

  factory DrawnLine.fromJson(Map<String, dynamic> json) => DrawnLine(
        points: (json['points'] as List)
            .map((p) => Offset((p['x'] as num).toDouble(), (p['y'] as num).toDouble()))
            .toList(),
        color: Color(json['color'] as int),
        strokeWidth: (json['width'] as num).toDouble(),
        isEraser: json['isEraser'] as bool? ?? false,
      );
}

class WorksheetItemData {
  final String title;
  final String shapeType; // 'square', 'triangle', 'star', 'heart', 'rectangle', 'oval', 'diamond', 'circle', 'hexagon', 'crescent', 'custom'
  final String? letterOrNumber;
  final String? emoji;

  const WorksheetItemData({
    required this.title,
    required this.shapeType,
    this.letterOrNumber,
    this.emoji,
  });
}

class WorksheetSheetData {
  final String title;
  final String subtitle;
  final List<WorksheetItemData> items;

  const WorksheetSheetData({
    required this.title,
    required this.subtitle,
    required this.items,
  });
}

class InteractiveWorksheetScreen extends StatefulWidget {
  final String initialCategory;

  const InteractiveWorksheetScreen({
    Key? key,
    this.initialCategory = 'Shapes',
  }) : super(key: key);

  @override
  State<InteractiveWorksheetScreen> createState() => _InteractiveWorksheetScreenState();
}

class _InteractiveWorksheetScreenState extends State<InteractiveWorksheetScreen> {
  int _currentSheetIndex = 0;
  Color _selectedColor = const Color(0xFF1E293B); // Black by default
  bool _isEraserMode = false;
  double _strokeWidth = 5.0;

  final Map<int, List<DrawnLine>> _sheetLines = {};
  DrawnLine? _currentLine;

  late ConfettiController _confettiController;

  static const List<Color> _palette = [
    Color(0xFF1E293B), // Black
    Color(0xFFEF4444), // Red
    Color(0xFF3B82F6), // Blue
    Color(0xFF22C55E), // Green
    Color(0xFFF97316), // Orange
    Color(0xFF8B5CF6), // Purple
    Color(0xFFFACC15), // Yellow
  ];

  late final List<WorksheetSheetData> _sheets;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _buildSheets();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _buildSheets() {
    _sheets = [
      // Sheet 1 (Shapes 1)
      const WorksheetSheetData(
        title: "Learn the Shapes",
        subtitle: "Trace each shape, say its name, then colour it in.",
        items: [
          WorksheetItemData(title: "Square", shapeType: "square"),
          WorksheetItemData(title: "Triangle", shapeType: "triangle"),
          WorksheetItemData(title: "Star", shapeType: "star"),
          WorksheetItemData(title: "Heart", shapeType: "heart"),
          WorksheetItemData(title: "Rectangle", shapeType: "rectangle"),
          WorksheetItemData(title: "Oval", shapeType: "oval"),
        ],
      ),
      // Sheet 2 (Shapes 2)
      const WorksheetSheetData(
        title: "Learn the Shapes",
        subtitle: "Trace each shape, say its name, then colour it in.",
        items: [
          WorksheetItemData(title: "Triangle", shapeType: "triangle"),
          WorksheetItemData(title: "Star", shapeType: "star"),
          WorksheetItemData(title: "Heart", shapeType: "heart"),
          WorksheetItemData(title: "Rectangle", shapeType: "rectangle"),
          WorksheetItemData(title: "Oval", shapeType: "oval"),
          WorksheetItemData(title: "Diamond", shapeType: "diamond"),
        ],
      ),
      // Sheet 3 (Shapes 3)
      const WorksheetSheetData(
        title: "Learn the Shapes",
        subtitle: "Trace each shape, say its name, then colour it in.",
        items: [
          WorksheetItemData(title: "Star", shapeType: "star"),
          WorksheetItemData(title: "Heart", shapeType: "heart"),
          WorksheetItemData(title: "Rectangle", shapeType: "rectangle"),
          WorksheetItemData(title: "Oval", shapeType: "oval"),
          WorksheetItemData(title: "Diamond", shapeType: "diamond"),
          WorksheetItemData(title: "Circle", shapeType: "circle"),
        ],
      ),
      // Sheet 4 (Shapes & Geometry)
      const WorksheetSheetData(
        title: "More Fun Shapes",
        subtitle: "Trace each shape, say its name, then colour it in.",
        items: [
          WorksheetItemData(title: "Circle", shapeType: "circle"),
          WorksheetItemData(title: "Diamond", shapeType: "diamond"),
          WorksheetItemData(title: "Hexagon", shapeType: "hexagon"),
          WorksheetItemData(title: "Crescent", shapeType: "crescent"),
          WorksheetItemData(title: "Pentagon", shapeType: "pentagon"),
          WorksheetItemData(title: "Star", shapeType: "star"),
        ],
      ),
      // Sheet 5 (Alphabet A - F)
      const WorksheetSheetData(
        title: "Alphabet Tracing A - F",
        subtitle: "Trace the letters, say the sounds, and color!",
        items: [
          WorksheetItemData(title: "Apple", shapeType: "letter", letterOrNumber: "A", emoji: "🍎"),
          WorksheetItemData(title: "Ball", shapeType: "letter", letterOrNumber: "B", emoji: "⚽"),
          WorksheetItemData(title: "Cat", shapeType: "letter", letterOrNumber: "C", emoji: "🐱"),
          WorksheetItemData(title: "Dog", shapeType: "letter", letterOrNumber: "D", emoji: "🐶"),
          WorksheetItemData(title: "Elephant", shapeType: "letter", letterOrNumber: "E", emoji: "🐘"),
          WorksheetItemData(title: "Fish", shapeType: "letter", letterOrNumber: "F", emoji: "🐟"),
        ],
      ),
      // Sheet 6 (Alphabet G - L)
      const WorksheetSheetData(
        title: "Alphabet Tracing G - L",
        subtitle: "Trace the letters, say the sounds, and color!",
        items: [
          WorksheetItemData(title: "Grapes", shapeType: "letter", letterOrNumber: "G", emoji: "🍇"),
          WorksheetItemData(title: "Hat", shapeType: "letter", letterOrNumber: "H", emoji: "🎩"),
          WorksheetItemData(title: "Ice Cream", shapeType: "letter", letterOrNumber: "I", emoji: "🍦"),
          WorksheetItemData(title: "Juice", shapeType: "letter", letterOrNumber: "J", emoji: "🧃"),
          WorksheetItemData(title: "Kite", shapeType: "letter", letterOrNumber: "K", emoji: "🪁"),
          WorksheetItemData(title: "Lion", shapeType: "letter", letterOrNumber: "L", emoji: "🦁"),
        ],
      ),
      // Sheet 7 (Numbers 1 - 6)
      const WorksheetSheetData(
        title: "Number Tracing 1 - 6",
        subtitle: "Count the items, trace the numbers, and color!",
        items: [
          WorksheetItemData(title: "One", shapeType: "number", letterOrNumber: "1", emoji: "⭐"),
          WorksheetItemData(title: "Two", shapeType: "number", letterOrNumber: "2", emoji: "🎈"),
          WorksheetItemData(title: "Three", shapeType: "number", letterOrNumber: "3", emoji: "🍎"),
          WorksheetItemData(title: "Four", shapeType: "number", letterOrNumber: "4", emoji: "🚗"),
          WorksheetItemData(title: "Five", shapeType: "number", letterOrNumber: "5", emoji: "🖐️"),
          WorksheetItemData(title: "Six", shapeType: "number", letterOrNumber: "6", emoji: "🎲"),
        ],
      ),
      // Sheet 8 (Numbers 7 - 12)
      const WorksheetSheetData(
        title: "Number Tracing 7 - 12",
        subtitle: "Count the items, trace the numbers, and color!",
        items: [
          WorksheetItemData(title: "Seven", shapeType: "number", letterOrNumber: "7", emoji: "🌈"),
          WorksheetItemData(title: "Eight", shapeType: "number", letterOrNumber: "8", emoji: "🐙"),
          WorksheetItemData(title: "Nine", shapeType: "number", letterOrNumber: "9", emoji: "🌸"),
          WorksheetItemData(title: "Ten", shapeType: "number", letterOrNumber: "10", emoji: "🔟"),
          WorksheetItemData(title: "Eleven", shapeType: "number", letterOrNumber: "11", emoji: "🚀"),
          WorksheetItemData(title: "Twelve", shapeType: "number", letterOrNumber: "12", emoji: "⏰"),
        ],
      ),
    ];
  }

  void _onPanStart(DragDownDetails details, BoxConstraints constraints) {
    HapticUtil.light();
    final point = details.localPosition;
    setState(() {
      _currentLine = DrawnLine(
        points: [point],
        color: _isEraserMode ? Colors.white : _selectedColor,
        strokeWidth: _isEraserMode ? 24.0 : _strokeWidth,
        isEraser: _isEraserMode,
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_currentLine == null) return;
    setState(() {
      _currentLine!.points.add(details.localPosition);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_currentLine == null) return;
    setState(() {
      _sheetLines.putIfAbsent(_currentSheetIndex, () => []).add(_currentLine!);
      _currentLine = null;
    });
  }

  void _clearCurrentSheet() {
    HapticUtil.medium();
    setState(() {
      _sheetLines[_currentSheetIndex] = [];
      _currentLine = null;
    });
    Get.rawSnackbar(
      message: "Worksheet drawing cleared!",
      duration: const Duration(seconds: 1),
      backgroundColor: AppColors.purplePrimary,
      borderRadius: 12,
      margin: const EdgeInsets.all(12),
    );
  }

  void _undo() {
    final list = _sheetLines[_currentSheetIndex];
    if (list != null && list.isNotEmpty) {
      HapticUtil.selection();
      setState(() {
        list.removeLast();
      });
    }
  }

  Future<void> _saveSnapshotToGallery() async {
    HapticUtil.heavy();
    AudioService.to.playBadgeUnlock();
    _confettiController.play();

    final lines = _sheetLines[_currentSheetIndex] ?? [];
    final childProfile = ProfileService.to.activeProfile;
    final profileId = childProfile?.id ?? 'default';
    final childName = childProfile?.name ?? 'Explorer';

    // Store drawing in Hive
    final box = Hive.box('art_gallery');
    final artwork = ArtworkModel(
      id: 'ws_${DateTime.now().millisecondsSinceEpoch}',
      profileId: profileId,
      title: "${_sheets[_currentSheetIndex].title} (Sheet ${_currentSheetIndex + 1})",
      strokesJson: jsonEncode(lines.map((l) => l.toJson()).toList()),
      createdAt: DateTime.now(),
    );
    await box.put(artwork.id, artwork.toJson());

    // Award rewards
    ProgressService.to.addStar();
    ProgressService.to.addXP(15);

    Get.rawSnackbar(
      title: "Worksheet Saved! 📸🌟",
      message: "Saved to $childName's Art Gallery! +1 Star ⭐ +15 XP",
      backgroundColor: AppColors.buttonGreen,
      icon: const Icon(Icons.photo_library_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      borderRadius: 16,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSheet = _sheets[_currentSheetIndex];
    final childName = ProfileService.to.activeProfile?.name ?? 'Explorer';
    final todayDate = "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}";

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // 1. Clean Top Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: const BoxDecoration(
                    color: AppColors.bgMid,
                    border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 1)),
                    boxShadow: [
                      BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 22),
                        onPressed: () {
                          HapticUtil.selection();
                          Get.back();
                        },
                      ),
                      Expanded(
                        child: Text(
                          widget.initialCategory,
                          style: AppTextStyles.displaySmall.copyWith(
                            color: AppColors.purplePrimary,
                            fontSize: 18,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.undo_rounded, color: AppColors.textSecondary, size: 22),
                        tooltip: "Undo",
                        onPressed: _undo,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.coral, size: 22),
                        tooltip: "Clear Drawing",
                        onPressed: _clearCurrentSheet,
                      ),
                      IconButton(
                        icon: const Icon(Icons.camera_alt_rounded, color: AppColors.buttonGreen, size: 22),
                        tooltip: "Save to Gallery",
                        onPressed: _saveSnapshotToGallery,
                      ),
                    ],
                  ),
                ),

                // 2. Scrollable Color Palette & Tool Ribbon (Never Overflows)
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.bgMid,
                    border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 1)),
                  ),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Palette Circles
                      ..._palette.map((c) {
                        final isSelected = !_isEraserMode && _selectedColor == c;
                        return GestureDetector(
                          onTap: () {
                            HapticUtil.selection();
                            setState(() {
                              _selectedColor = c;
                              _isEraserMode = false;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c,
                              border: Border.all(
                                color: isSelected ? AppColors.purplePrimary : AppColors.borderLight,
                                width: isSelected ? 3.0 : 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.purplePrimary.withOpacity(0.35),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      Container(width: 1, height: 24, color: AppColors.borderLight, margin: const EdgeInsets.symmetric(vertical: 4)),
                      const SizedBox(width: 8),

                      // Erase Toggle Pill
                      GestureDetector(
                        onTap: () {
                          HapticUtil.selection();
                          setState(() {
                            _isEraserMode = !_isEraserMode;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isEraserMode ? AppColors.coral : AppColors.bgLight,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _isEraserMode ? AppColors.coral : AppColors.borderLight,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("🧽", style: TextStyle(fontSize: 14)),
                              const SizedBox(width: 4),
                              Text(
                                "Eraser",
                                style: TextStyle(
                                  color: _isEraserMode ? Colors.white : AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Main Worksheet Paper Container with Interactive Drawing
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                        boxShadow: const [
                          BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4)),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Stack(
                              children: [
                                // Background Worksheet Content (Underlay)
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // Blue/Purple Header Banner
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF4F46E5), Color(0xFF8B5CF6)],
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              currentSheet.title,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 17,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              currentSheet.subtitle,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 10.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      // Name & Date Line
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Name: $childName",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                          Text(
                                            "Date: $todayDate",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 6),

                                      // 6 Boxes Grid (2 cols x 3 rows)
                                      Expanded(
                                        child: GridView.builder(
                                          physics: const NeverScrollableScrollPhysics(),
                                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 10,
                                            mainAxisSpacing: 10,
                                            childAspectRatio: 1.18,
                                          ),
                                          itemCount: currentSheet.items.length,
                                          itemBuilder: (context, idx) {
                                            final item = currentSheet.items[idx];
                                            return _buildWorksheetBox(item);
                                          },
                                        ),
                                      ),

                                      // Footer Watermark
                                      const Align(
                                        alignment: Alignment.bottomRight,
                                        child: Padding(
                                          padding: EdgeInsets.only(top: 2),
                                          child: Text(
                                            "★ Little Sparks",
                                            style: TextStyle(
                                              color: Color(0xFF94A3B8),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Interactive Drawing Canvas (Overlay)
                                Positioned.fill(
                                  child: GestureDetector(
                                    onPanDown: (details) => _onPanStart(details, constraints),
                                    onPanUpdate: _onPanUpdate,
                                    onPanEnd: _onPanEnd,
                                    child: CustomPaint(
                                      painter: _WorksheetDrawingPainter(
                                        lines: _sheetLines[_currentSheetIndex] ?? [],
                                        currentLine: _currentLine,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Bottom Controls Bar (Matching Screenshot)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Camera / Snapshot Button
                      GestureDetector(
                        onTap: _saveSnapshotToGallery,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFCBD5E1),
                            boxShadow: const [
                              BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
                            ],
                          ),
                          child: const Center(
                            child: Text("📷", style: TextStyle(fontSize: 22)),
                          ),
                        ),
                      ),

                      // Sheet Navigation (< Sheet 1 / 8 >)
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF3B82F6), size: 18),
                            onPressed: _currentSheetIndex > 0
                                ? () {
                                    HapticUtil.selection();
                                    AudioService.to.playTap();
                                    setState(() {
                                      _currentSheetIndex--;
                                    });
                                  }
                                : null,
                          ),
                          Text(
                            "Sheet ${_currentSheetIndex + 1} / ${_sheets.length}",
                            style: const TextStyle(
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF3B82F6), size: 18),
                            onPressed: _currentSheetIndex < _sheets.length - 1
                                ? () {
                                    HapticUtil.selection();
                                    AudioService.to.playTap();
                                    setState(() {
                                      _currentSheetIndex++;
                                    });
                                  }
                                : null,
                          ),
                        ],
                      ),

                      // Clear Current Sheet Button
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Color(0xFF64748B), size: 24),
                        tooltip: "Clear Drawing",
                        onPressed: _clearCurrentSheet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Confetti Celebration
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.gold,
                AppColors.coral,
                AppColors.mint,
                AppColors.lavender,
                AppColors.skyBlue,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorksheetBox(WorksheetItemData item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Dotted Shape Outline
          Expanded(
            child: Center(
              child: item.shapeType == 'letter' || item.shapeType == 'number'
                  ? Text(
                      item.letterOrNumber ?? "",
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF94A3B8),
                        fontFamily: 'FredokaOne',
                      ),
                    )
                  : CustomPaint(
                      size: const Size(60, 60),
                      painter: _DottedShapeOutlinePainter(
                        shapeType: item.shapeType,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          // Shape Label
          Text(
            item.title,
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Dotted Shape Outline Painter
// ─────────────────────────────────────────────────────────────────
class _DottedShapeOutlinePainter extends CustomPainter {
  final String shapeType;
  final Color color;

  _DottedShapeOutlinePainter({required this.shapeType, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;
    final double radius = math.min(cx, cy) * 0.88;

    final Path path = Path();

    switch (shapeType) {
      case 'square':
        final double side = radius * 1.4;
        path.addRect(Rect.fromCenter(center: Offset(cx, cy), width: side, height: side));
        break;
      case 'triangle':
        path.moveTo(cx, cy - radius);
        path.lineTo(cx + radius * math.cos(math.pi / 6), cy + radius * math.sin(math.pi / 6));
        path.lineTo(cx - radius * math.cos(math.pi / 6), cy + radius * math.sin(math.pi / 6));
        path.close();
        break;
      case 'star':
        const int numPoints = 5;
        const double step = math.pi / numPoints;
        final double outerR = radius;
        final double innerR = radius * 0.44;
        double angle = -math.pi / 2;
        path.moveTo(cx + outerR * math.cos(angle), cy + outerR * math.sin(angle));
        for (int i = 0; i < numPoints; i++) {
          angle += step;
          path.lineTo(cx + innerR * math.cos(angle), cy + innerR * math.sin(angle));
          angle += step;
          path.lineTo(cx + outerR * math.cos(angle), cy + outerR * math.sin(angle));
        }
        path.close();
        break;
      case 'heart':
        final double topY = cy - radius * 0.45;
        final double botY = cy + radius * 0.95;
        path.moveTo(cx, topY + radius * 0.35);
        path.cubicTo(cx - radius * 0.8, topY - radius * 0.35, cx - radius * 1.25, cy - radius * 0.1, cx, botY);
        path.cubicTo(cx + radius * 1.25, cy - radius * 0.1, cx + radius * 0.8, topY - radius * 0.35, cx, topY + radius * 0.35);
        path.close();
        break;
      case 'rectangle':
        path.addRect(Rect.fromCenter(center: Offset(cx, cy), width: radius * 1.7, height: radius * 1.05));
        break;
      case 'oval':
        path.addOval(Rect.fromCenter(center: Offset(cx, cy), width: radius * 1.7, height: radius * 1.05));
        break;
      case 'diamond':
        path.moveTo(cx, cy - radius);
        path.lineTo(cx + radius * 0.85, cy);
        path.lineTo(cx, cy + radius);
        path.lineTo(cx - radius * 0.85, cy);
        path.close();
        break;
      case 'circle':
        path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: radius * 0.9));
        break;
      case 'hexagon':
        const int pts = 6;
        const double stp = (2 * math.pi) / pts;
        path.moveTo(cx + radius * math.cos(-math.pi / 2), cy + radius * math.sin(-math.pi / 2));
        for (int i = 1; i < pts; i++) {
          path.lineTo(cx + radius * math.cos(-math.pi / 2 + i * stp), cy + radius * math.sin(-math.pi / 2 + i * stp));
        }
        path.close();
        break;
      case 'crescent':
        path.addArc(Rect.fromCircle(center: Offset(cx - radius * 0.2, cy), radius: radius * 0.9), -math.pi / 2, math.pi);
        path.arcTo(Rect.fromCircle(center: Offset(cx + radius * 0.2, cy), radius: radius * 0.7), math.pi / 2, -math.pi, false);
        path.close();
        break;
      case 'pentagon':
        const int pts = 5;
        const double stp = (2 * math.pi) / pts;
        path.moveTo(cx + radius * math.cos(-math.pi / 2), cy + radius * math.sin(-math.pi / 2));
        for (int i = 1; i < pts; i++) {
          path.lineTo(cx + radius * math.cos(-math.pi / 2 + i * stp), cy + radius * math.sin(-math.pi / 2 + i * stp));
        }
        path.close();
        break;
      default:
        path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
        break;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DottedShapeOutlinePainter oldDelegate) =>
      oldDelegate.shapeType != shapeType || oldDelegate.color != color;
}

// ─────────────────────────────────────────────────────────────────
// Worksheet Drawing Painter
// ─────────────────────────────────────────────────────────────────
class _WorksheetDrawingPainter extends CustomPainter {
  final List<DrawnLine> lines;
  final DrawnLine? currentLine;

  _WorksheetDrawingPainter({required this.lines, this.currentLine});

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      _drawLine(canvas, line);
    }
    if (currentLine != null) {
      _drawLine(canvas, currentLine!);
    }
  }

  void _drawLine(Canvas canvas, DrawnLine line) {
    if (line.points.isEmpty) return;

    final Paint paint = Paint()
      ..color = line.color
      ..strokeWidth = line.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (line.points.length == 1) {
      canvas.drawCircle(line.points.first, line.strokeWidth / 2, Paint()..color = line.color);
      return;
    }

    final Path path = Path();
    path.moveTo(line.points.first.dx, line.points.first.dy);

    for (int i = 1; i < line.points.length; i++) {
      final p0 = line.points[i - 1];
      final p1 = line.points[i];
      final midPoint = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, midPoint.dx, midPoint.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WorksheetDrawingPainter oldDelegate) => true;
}
