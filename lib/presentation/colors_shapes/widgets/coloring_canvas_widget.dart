import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../services/tts_service.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../../core/utils/haptic_util.dart';
import '../colors_shapes_controller.dart';

class ColoringRegion {
  final String name;
  final Path path;
  final Color targetColor;
  Color color;

  ColoringRegion({
    required this.name,
    required this.path,
    required this.targetColor,
    this.color = Colors.white,
  });

  ColoringRegion copyWithTargetColor() {
    return ColoringRegion(
      name: name,
      path: path,
      targetColor: targetColor,
      color: targetColor,
    );
  }
}

class ColoringCanvasWidget extends StatefulWidget {
  final String activeObject;
  final Color activeColor;

  const ColoringCanvasWidget({
    Key? key,
    required this.activeObject,
    required this.activeColor,
  }) : super(key: key);

  @override
  State<ColoringCanvasWidget> createState() => _ColoringCanvasWidgetState();
}

class _ColoringCanvasWidgetState extends State<ColoringCanvasWidget> {
  List<ColoringRegion> _regions = [];
  List<ColoringRegion> _targetGuideRegions = [];
  String _loadedObject = '';

  @override
  void didUpdateWidget(covariant ColoringCanvasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeObject != _loadedObject) {
      _initializeRegions();
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeRegions();
  }

  void _initializeRegions() {
    _loadedObject = widget.activeObject;
    _regions.clear();

    const size = Size(260, 260);
    final w = size.width;
    final h = size.height;

    switch (widget.activeObject) {
      case 'Lion 🦁':
        // 1. Mane (Large outer circle)
        final mane = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.42), radius: 82.0));

        // 2. Body / Paws
        final body = Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.25, h * 0.65, w * 0.5, h * 0.30),
            const Radius.circular(20.0),
          ));

        // 3. Face
        final face = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.42), radius: 52.0));

        // 4. Left Ear & Right Ear
        final earL = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.28, h * 0.24), radius: 18.0));
        final earR = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.72, h * 0.24), radius: 18.0));
        final ears = Path.combine(PathOperation.union, earL, earR);

        // 5. Muzzle
        final muzzle = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.48), radius: 24.0));

        // 6. Nose
        final nose = Path()
          ..moveTo(w * 0.45, h * 0.42)
          ..lineTo(w * 0.55, h * 0.42)
          ..lineTo(w * 0.5, h * 0.48)
          ..close();

        _regions.add(ColoringRegion(name: "Lion's Mane", path: mane, targetColor: const Color(0xFFD97706)));
        _regions.add(ColoringRegion(name: "Body & Paws", path: body, targetColor: const Color(0xFFFBBF24)));
        _regions.add(ColoringRegion(name: "Ears", path: ears, targetColor: const Color(0xFFF59E0B)));
        _regions.add(ColoringRegion(name: "Face", path: face, targetColor: const Color(0xFFFDE047)));
        _regions.add(ColoringRegion(name: "Muzzle", path: muzzle, targetColor: const Color(0xFFFEF3C7)));
        _regions.add(ColoringRegion(name: "Nose", path: nose, targetColor: const Color(0xFF78350F)));
        break;

      case 'Cheetah 🐆':
        // 1. Body & Legs
        final body = Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.2, h * 0.5, w * 0.6, h * 0.42),
            const Radius.circular(24.0),
          ));

        // 2. Tail
        final tail = Path()
          ..moveTo(w * 0.75, h * 0.75)
          ..quadraticBezierTo(w * 0.95, h * 0.7, w * 0.9, h * 0.5)
          ..lineTo(w * 0.85, h * 0.52)
          ..quadraticBezierTo(w * 0.88, h * 0.68, w * 0.75, h * 0.7)
          ..close();

        // 3. Head & Ears
        final head = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.4, h * 0.3), radius: 46.0));
        final earL = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.24, h * 0.16), radius: 14.0));
        final earR = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.54, h * 0.16), radius: 14.0));
        final headWithEars = Path.combine(PathOperation.union, head, Path.combine(PathOperation.union, earL, earR));

        // 4. Muzzle
        final muzzle = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.38, h * 0.36), radius: 18.0));

        // 5. Spots
        final spots = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.32, h * 0.6), radius: 7.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.48, h * 0.62), radius: 8.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.62, h * 0.65), radius: 7.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.4, h * 0.78), radius: 8.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.58, h * 0.8), radius: 7.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.32, h * 0.24), radius: 5.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.48, h * 0.24), radius: 5.0));

        _regions.add(ColoringRegion(name: "Tail", path: tail, targetColor: const Color(0xFFD97706)));
        _regions.add(ColoringRegion(name: "Body", path: body, targetColor: const Color(0xFFF59E0B)));
        _regions.add(ColoringRegion(name: "Head & Ears", path: headWithEars, targetColor: const Color(0xFFFBBF24)));
        _regions.add(ColoringRegion(name: "Muzzle", path: muzzle, targetColor: const Color(0xFFFEF3C7)));
        _regions.add(ColoringRegion(name: "Cheetah Spots", path: spots, targetColor: const Color(0xFF1E293B)));
        break;

      case 'Elephant 🐘':
        // 1. Body
        final body = Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.2, h * 0.45, w * 0.65, h * 0.48),
            const Radius.circular(28.0),
          ));

        // 2. Ears
        final earL = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.22, h * 0.32), radius: 36.0));
        final earR = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.72, h * 0.32), radius: 36.0));
        final ears = Path.combine(PathOperation.union, earL, earR);

        // 3. Head
        final head = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.47, h * 0.32), radius: 44.0));

        // 4. Trunk
        final trunk = Path()
          ..moveTo(w * 0.42, h * 0.38)
          ..quadraticBezierTo(w * 0.42, h * 0.75, w * 0.58, h * 0.75)
          ..quadraticBezierTo(w * 0.62, h * 0.68, w * 0.54, h * 0.68)
          ..quadraticBezierTo(w * 0.48, h * 0.68, w * 0.48, h * 0.38)
          ..close();

        // 5. Tusks
        final tuskL = Path()
          ..moveTo(w * 0.38, h * 0.44)
          ..quadraticBezierTo(w * 0.34, h * 0.56, w * 0.32, h * 0.54)
          ..lineTo(w * 0.40, h * 0.46)
          ..close();
        final tuskR = Path()
          ..moveTo(w * 0.54, h * 0.44)
          ..quadraticBezierTo(w * 0.60, h * 0.56, w * 0.62, h * 0.54)
          ..lineTo(w * 0.52, h * 0.46)
          ..close();
        final tusks = Path.combine(PathOperation.union, tuskL, tuskR);

        _regions.add(ColoringRegion(name: "Ears", path: ears, targetColor: const Color(0xFF64748B)));
        _regions.add(ColoringRegion(name: "Elephant Body", path: body, targetColor: const Color(0xFF94A3B8)));
        _regions.add(ColoringRegion(name: "Head", path: head, targetColor: const Color(0xFF94A3B8)));
        _regions.add(ColoringRegion(name: "Trunk", path: trunk, targetColor: const Color(0xFF64748B)));
        _regions.add(ColoringRegion(name: "Tusks", path: tusks, targetColor: Colors.white));
        break;

      case 'Giraffe 🦒':
        // 1. Body
        final body = Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.4, h * 0.55, w * 0.48, h * 0.38),
            const Radius.circular(20.0),
          ));

        // 2. Tall Neck & Head
        final neck = Path()
          ..moveTo(w * 0.28, h * 0.25)
          ..lineTo(w * 0.46, h * 0.6)
          ..lineTo(w * 0.36, h * 0.62)
          ..lineTo(w * 0.22, h * 0.28)
          ..close();
        final head = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.25, h * 0.2), radius: 28.0));
        final neckHead = Path.combine(PathOperation.union, neck, head);

        // 3. Horns & Ears
        final horns = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.2, h * 0.1), radius: 8.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.3, h * 0.1), radius: 8.0));

        // 4. Muzzle
        final muzzle = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.18, h * 0.22), radius: 14.0));

        // 5. Patches / Spots
        final patches = Path()
          ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.26, h * 0.32, 18, 22), const Radius.circular(6)))
          ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.32, h * 0.44, 20, 24), const Radius.circular(6)))
          ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.5, h * 0.62, 24, 24), const Radius.circular(6)))
          ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.68, h * 0.66, 22, 22), const Radius.circular(6)));

        _regions.add(ColoringRegion(name: "Giraffe Body", path: body, targetColor: const Color(0xFFFBBF24)));
        _regions.add(ColoringRegion(name: "Long Neck & Head", path: neckHead, targetColor: const Color(0xFFFBBF24)));
        _regions.add(ColoringRegion(name: "Horns & Ears", path: horns, targetColor: const Color(0xFF92400E)));
        _regions.add(ColoringRegion(name: "Muzzle", path: muzzle, targetColor: const Color(0xFFFEF3C7)));
        _regions.add(ColoringRegion(name: "Giraffe Patches", path: patches, targetColor: const Color(0xFFB45309)));
        break;

      case 'Butterfly 🦋':
        // 1. Upper Left & Right Wings
        final upWingL = Path()
          ..addOval(Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.40, h * 0.42));
        final upWingR = Path()
          ..addOval(Rect.fromLTWH(w * 0.52, h * 0.12, w * 0.40, h * 0.42));

        // 2. Lower Left & Right Wings
        final lowWingL = Path()
          ..addOval(Rect.fromLTWH(w * 0.14, h * 0.48, w * 0.34, h * 0.38));
        final lowWingR = Path()
          ..addOval(Rect.fromLTWH(w * 0.52, h * 0.48, w * 0.34, h * 0.38));

        // 3. Body & Antennae
        final body = Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.46, h * 0.22, w * 0.08, h * 0.56),
            const Radius.circular(10.0),
          ));

        // 4. Wing Patterns / Dots
        final wingDots = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.28, h * 0.32), radius: 14.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.72, h * 0.32), radius: 14.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.31, h * 0.65), radius: 10.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.69, h * 0.65), radius: 10.0));

        _regions.add(ColoringRegion(name: "Top Wings", path: Path.combine(PathOperation.union, upWingL, upWingR), targetColor: const Color(0xFF38BDF8)));
        _regions.add(ColoringRegion(name: "Bottom Wings", path: Path.combine(PathOperation.union, lowWingL, lowWingR), targetColor: const Color(0xFFA855F7)));
        _regions.add(ColoringRegion(name: "Butterfly Body", path: body, targetColor: const Color(0xFF1E293B)));
        _regions.add(ColoringRegion(name: "Wing Dots", path: wingDots, targetColor: const Color(0xFFFDE047)));
        break;

      case 'House 🏠':
        // 1. Roof
        final roof = Path()
          ..moveTo(w * 0.5, h * 0.1)
          ..lineTo(w * 0.9, h * 0.45)
          ..lineTo(w * 0.1, h * 0.45)
          ..close();
        
        // 2. Body
        final body = Path()
          ..addRect(Rect.fromLTWH(w * 0.2, h * 0.45, w * 0.6, h * 0.45));

        // 3. Door
        final door = Path()
          ..addRect(Rect.fromLTWH(w * 0.4, h * 0.62, w * 0.2, h * 0.28));

        // 4. Window
        final window = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.3), radius: 18.0));

        _regions.add(ColoringRegion(name: 'Roof', path: roof, targetColor: const Color(0xFFEF4444)));
        _regions.add(ColoringRegion(name: 'Walls', path: body, targetColor: const Color(0xFF60A5FA)));
        _regions.add(ColoringRegion(name: 'Door', path: door, targetColor: const Color(0xFF854D0E)));
        _regions.add(ColoringRegion(name: 'Window', path: window, targetColor: const Color(0xFFFBBF24)));
        break;

      case 'Tree 🌳':
        // 1. Trunk
        final trunk = Path()
          ..addRect(Rect.fromLTWH(w * 0.42, h * 0.6, w * 0.16, h * 0.3));

        // 2. Foliage
        final leaf1 = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.3), radius: 50.0));
        final leaf2 = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.35, h * 0.45), radius: 42.0));
        final leaf3 = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.65, h * 0.45), radius: 42.0));

        final foliage = Path.combine(PathOperation.union, leaf1, leaf2);
        final finalFoliage = Path.combine(PathOperation.union, foliage, leaf3);

        // 3. Apples
        final apples = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.4, h * 0.35), radius: 9.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.6, h * 0.32), radius: 9.0))
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.45), radius: 9.0));

        _regions.add(ColoringRegion(name: 'Trunk', path: trunk, targetColor: const Color(0xFF78350F)));
        _regions.add(ColoringRegion(name: 'Leaves', path: finalFoliage, targetColor: const Color(0xFF22C55E)));
        _regions.add(ColoringRegion(name: 'Apples', path: apples, targetColor: const Color(0xFFEF4444)));
        break;

      case 'Balloon 🎈':
        // 1. Balloon
        final ball = Path()
          ..addOval(Rect.fromLTWH(w * 0.2, h * 0.1, w * 0.6, h * 0.65));

        // 2. String
        final str = Path()
          ..moveTo(w * 0.5, h * 0.75)
          ..quadraticBezierTo(w * 0.45, h * 0.82, w * 0.5, h * 0.92)
          ..lineTo(w * 0.52, h * 0.92)
          ..quadraticBezierTo(w * 0.47, h * 0.82, w * 0.52, h * 0.75)
          ..close();

        _regions.add(ColoringRegion(name: 'Balloon', path: ball, targetColor: const Color(0xFFEC4899)));
        _regions.add(ColoringRegion(name: 'String', path: str, targetColor: const Color(0xFFCBD5E1)));
        break;

      case 'Flower 🌸':
        // 1. Stem
        final stem = Path()
          ..addRect(Rect.fromLTWH(w * 0.47, h * 0.5, w * 0.06, h * 0.45));

        // 2. Leaves
        final leafL = Path()
          ..moveTo(w * 0.47, h * 0.7)
          ..quadraticBezierTo(w * 0.3, h * 0.62, w * 0.35, h * 0.75)
          ..quadraticBezierTo(w * 0.44, h * 0.76, w * 0.47, h * 0.72)
          ..close();

        // 3. Flower Center
        final center = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.35), radius: 26.0));

        // 4. Petals (5 petals surrounding center)
        final petals = Path();
        final angles = [0.0, 72.0, 144.0, 216.0, 288.0];
        const double dist = 38.0;
        const double radius = 24.0;

        for (final angle in angles) {
          final rad = angle * 3.14159 / 180.0;
          final cx = w * 0.5 + dist * math.cos(rad);
          final cy = h * 0.35 + dist * math.sin(rad);
          petals.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
        }

        _regions.add(ColoringRegion(name: 'Stem', path: stem, targetColor: const Color(0xFF22C55E)));
        _regions.add(ColoringRegion(name: 'Leaves', path: leafL, targetColor: const Color(0xFF16A34A)));
        _regions.add(ColoringRegion(name: 'Petals', path: petals, targetColor: const Color(0xFFEC4899)));
        _regions.add(ColoringRegion(name: 'Flower Center', path: center, targetColor: const Color(0xFFFBBF24)));
        break;

      case 'Car 🚗':
        // 1. Top Cabin
        final cabin = Path()
          ..moveTo(w * 0.3, h * 0.32)
          ..lineTo(w * 0.45, h * 0.2)
          ..lineTo(w * 0.68, h * 0.2)
          ..lineTo(w * 0.8, h * 0.32)
          ..close();

        // 2. Lower Body
        final carBody = Path()
          ..moveTo(w * 0.1, h * 0.32)
          ..lineTo(w * 0.9, h * 0.32)
          ..lineTo(w * 0.9, h * 0.6)
          ..lineTo(w * 0.1, h * 0.6)
          ..close();

        // 3. Wheels
        final wheelF = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.28, h * 0.64), radius: 24.0));
        final wheelB = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * 0.72, h * 0.64), radius: 24.0));

        _regions.add(ColoringRegion(name: 'Windows', path: cabin, targetColor: const Color(0xFF38BDF8)));
        _regions.add(ColoringRegion(name: 'Car Body', path: carBody, targetColor: const Color(0xFFEF4444)));
        _regions.add(ColoringRegion(name: 'Front Wheel', path: wheelF, targetColor: const Color(0xFF1E293B)));
        _regions.add(ColoringRegion(name: 'Back Wheel', path: wheelB, targetColor: const Color(0xFF1E293B)));
        break;

      default:
        final r = Path()..addRect(Rect.fromLTWH(20, 20, 220, 220));
        _regions.add(ColoringRegion(name: 'Square', path: r, targetColor: AppColors.lavender));
        break;
    }

    // Build the Target Dummy Guide regions with prefilled target colors
    _targetGuideRegions = _regions.map((r) => r.copyWithTargetColor()).toList();
    setState(() {});
  }

  void _handleTap(TapUpDetails details) {
    final RenderBox box = context.findRenderObject() as RenderBox;
    final Offset localOffset = box.globalToLocal(details.globalPosition);

    for (int i = _regions.length - 1; i >= 0; i--) {
      final reg = _regions[i];
      if (reg.path.contains(localOffset)) {
        HapticUtil.light();
        AudioService.to.playTap();

        setState(() {
          reg.color = widget.activeColor;
        });

        // TTS Voice Feedback e.g., "Painting Lion's Mane Red!"
        final controller = Get.find<ColorsShapesController>();
        final activeColorName = controller.colorsList.firstWhere(
          (c) => c.colorHex == widget.activeColor.value,
          orElse: () => controller.colorsList[0],
        ).name;
        TtsService.to.speak("Painting ${reg.name} $activeColorName!");

        _checkFullyColored();
        break;
      }
    }
  }

  void _checkFullyColored() {
    final bool allColored = _regions.every((r) => r.color != Colors.white);
    if (allColored) {
      Future.delayed(const Duration(milliseconds: 500), () {
        HapticUtil.medium();
        AudioService.to.playStar();
        
        ProgressService.to.addStar();
        ProgressService.to.addCoins(10);
        ProgressService.to.addXP(25);

        // Check if colors match the reference dummy guide
        int matchedCount = 0;
        for (final r in _regions) {
          if (r.color.value == r.targetColor.value) {
            matchedCount++;
          }
        }

        final isPerfectMatch = (matchedCount == _regions.length);
        if (isPerfectMatch) {
          TtsService.to.speak("Masterpiece! You matched all the colors perfectly!");
        } else {
          TtsService.to.speak("Wonderful artwork! You colored the whole ${widget.activeObject}!");
        }

        Get.rawSnackbar(
          titleText: Text(
            isPerfectMatch ? "🌟 Perfect Color Match! 🌟" : "🎨 Master Artist! 🎨",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              fontFamily: 'FredokaOne',
            ),
          ),
          messageText: Text(
            isPerfectMatch
                ? "You matched the reference picture perfectly! +2 Stars +10 Coins 🪙"
                : "You painted the whole ${widget.activeObject}! +1 Star +5 Coins 🪙",
            style: const TextStyle(color: Colors.white70, fontSize: 14.0),
          ),
          backgroundColor: isPerfectMatch ? AppColors.mint : AppColors.gold,
          borderRadius: 20,
          margin: const EdgeInsets.all(16.0),
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Reference "Dummy / Guide Picture" (Target Preview Header & Card)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(18.0),
              border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
            ),
            child: Row(
              children: [
                // Mini Reference Picture Frame
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    TtsService.to.speak("This is the guide picture for ${widget.activeObject}. Match these colors!");
                  },
                  child: Container(
                    width: 58.0,
                    height: 58.0,
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: AppColors.warningOrange, width: 2.0),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.warningOrange.withOpacity(0.25),
                          blurRadius: 8.0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.0),
                      child: Transform.scale(
                        scale: 0.22,
                        child: CustomPaint(
                          size: const Size(260, 260),
                          painter: ColoringBookPainter(regions: _targetGuideRegions),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),

                // Guide Info Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text("🎯", style: TextStyle(fontSize: 14.0)),
                          const SizedBox(width: 4.0),
                          Text(
                            "Reference Guide Picture",
                            style: AppTextStyles.bodySmallBold.copyWith(
                              color: const Color(0xFF78350F),
                              fontSize: 13.0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        "Look at the sample and match the colors! 🌟",
                        style: AppTextStyles.bodySmall.copyWith(
                          color: const Color(0xFF92400E),
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Hear hint button
                IconButton(
                  onPressed: () {
                    HapticUtil.light();
                    TtsService.to.speak("Look at the guide picture on the left and paint ${widget.activeObject}!");
                  },
                  icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF78350F), size: 22.0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10.0),

        // Main Interactive Coloring Canvas Box
        GestureDetector(
          onTapUp: _handleTap,
          child: Container(
            width: 270,
            height: 270,
            decoration: BoxDecoration(
              color: AppColors.bgMid,
              borderRadius: BorderRadius.circular(26.0),
              border: Border.all(color: AppColors.borderLight, width: 2.0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 12.0,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: CustomPaint(
              size: const Size(260, 260),
              painter: ColoringBookPainter(regions: _regions),
            ),
          )
              .animate(key: ValueKey(widget.activeObject))
              .scale(begin: const Offset(0.92, 0.92), duration: 280.ms, curve: Curves.easeOutBack),
        ),
        const SizedBox(height: 10.0),
        Text(
          "Tap any part to paint with selected color 🎨",
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 13.0),
        ),
      ],
    );
  }
}

class ColoringBookPainter extends CustomPainter {
  final List<ColoringRegion> regions;

  ColoringBookPainter({required this.regions});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw region fills
    for (final reg in regions) {
      final Paint fillPaint = Paint()
        ..color = reg.color
        ..style = PaintingStyle.fill;
      canvas.drawPath(reg.path, fillPaint);
    }

    // 2. Draw sharp dark stroke borders so shapes are clearly outlined on white
    final Paint strokePaint = Paint()
      ..color = const Color(0xFF334155) // Slate-700 dark outline
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final reg in regions) {
      canvas.drawPath(reg.path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

