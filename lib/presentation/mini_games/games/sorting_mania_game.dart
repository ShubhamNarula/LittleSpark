import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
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

enum SortingMode { colors, size, category }

class _SortItem {
  final String name;
  final String emoji;
  final String binKey;
  final Color color;
  final double scale;

  const _SortItem({
    required this.name,
    required this.emoji,
    required this.binKey,
    required this.color,
    this.scale = 1.0,
  });
}

class _SortBin {
  final String key;
  final String label;
  final String icon;
  final Color color;
  final Color bgColor;

  const _SortBin({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
  });
}

/// Bimi Boo & RV AppStudios Inspired Sorting Game:
/// Mode 1: Color Sorting Baskets
/// Mode 2: Big, Medium & Small Size Sorting
/// Mode 3: Category Sorting (Animals vs Vehicles vs Fruits)
class SortingManiaGame extends StatefulWidget {
  const SortingManiaGame({super.key});

  @override
  State<SortingManiaGame> createState() => _SortingManiaGameState();
}

class _SortingManiaGameState extends State<SortingManiaGame> {
  final _rand = Random();
  late ConfettiController _confetti;

  SortingMode _mode = SortingMode.colors;
  int _round = 0;
  final int _totalRounds = 6;
  int _score = 0;

  late _SortItem _currentItem;
  late List<_SortBin> _bins;
  bool _isAnimatingOut = false;

  static const List<_SortBin> _colorBins = [
    _SortBin(key: 'red', label: 'Red', icon: '🔴', color: Color(0xFFEF4444), bgColor: Color(0xFFFEE2E2)),
    _SortBin(key: 'yellow', label: 'Yellow', icon: '🟡', color: Color(0xFFEAB308), bgColor: Color(0xFFFEF3C7)),
    _SortBin(key: 'green', label: 'Green', icon: '🟢', color: Color(0xFF22C55E), bgColor: Color(0xFFD1FAE5)),
    _SortBin(key: 'blue', label: 'Blue', icon: '🔵', color: Color(0xFF3B82F6), bgColor: Color(0xFFE0F2FE)),
  ];

  static const List<_SortItem> _colorItems = [
    _SortItem(name: 'Red Apple', emoji: '🍎', binKey: 'red', color: Color(0xFFEF4444)),
    _SortItem(name: 'Strawberry', emoji: '🍓', binKey: 'red', color: Color(0xFFEF4444)),
    _SortItem(name: 'Fire Truck', emoji: '🚒', binKey: 'red', color: Color(0xFFEF4444)),
    _SortItem(name: 'Banana', emoji: '🍌', binKey: 'yellow', color: Color(0xFFEAB308)),
    _SortItem(name: 'Sunny Star', emoji: '⭐', binKey: 'yellow', color: Color(0xFFEAB308)),
    _SortItem(name: 'Lemon', emoji: '🍋', binKey: 'yellow', color: Color(0xFFEAB308)),
    _SortItem(name: 'Green Frog', emoji: '🐸', binKey: 'green', color: Color(0xFF22C55E)),
    _SortItem(name: 'Broccoli', emoji: '🥦', binKey: 'green', color: Color(0xFF22C55E)),
    _SortItem(name: 'Turtle', emoji: '🐢', binKey: 'green', color: Color(0xFF22C55E)),
    _SortItem(name: 'Blue Whale', emoji: '🐳', binKey: 'blue', color: Color(0xFF3B82F6)),
    _SortItem(name: 'Blueberry', emoji: '🫐', binKey: 'blue', color: Color(0xFF3B82F6)),
    _SortItem(name: 'Jeans', emoji: '👖', binKey: 'blue', color: Color(0xFF3B82F6)),
  ];

  static const List<_SortBin> _sizeBins = [
    _SortBin(key: 'small', label: 'Small', icon: '🌱', color: Color(0xFF10B981), bgColor: Color(0xFFD1FAE5)),
    _SortBin(key: 'medium', label: 'Medium', icon: '🌿', color: Color(0xFF3B82F6), bgColor: Color(0xFFE0F2FE)),
    _SortBin(key: 'big', label: 'Big', icon: '🌳', color: Color(0xFFF97316), bgColor: Color(0xFFFFEDD5)),
  ];

  static const List<Map<String, String>> _sizeSubjectPool = [
    {'name': 'Bear', 'emoji': '🐻'},
    {'name': 'Car', 'emoji': '🚗'},
    {'name': 'Apple', 'emoji': '🍎'},
    {'name': 'Rocket', 'emoji': '🚀'},
    {'name': 'Ball', 'emoji': '⚽'},
    {'name': 'Duck', 'emoji': '🦆'},
  ];

  static const List<_SortBin> _categoryBins = [
    _SortBin(key: 'animal', label: 'Animals', icon: '🐾', color: Color(0xFF10B981), bgColor: Color(0xFFD1FAE5)),
    _SortBin(key: 'vehicle', label: 'Vehicles', icon: '🚗', color: Color(0xFF3B82F6), bgColor: Color(0xFFE0F2FE)),
    _SortBin(key: 'fruit', label: 'Fruits', icon: '🍓', color: Color(0xFFEC4899), bgColor: Color(0xFFFCE7F3)),
  ];

  static const List<_SortItem> _categoryItems = [
    _SortItem(name: 'Lion', emoji: '🦁', binKey: 'animal', color: Color(0xFF10B981)),
    _SortItem(name: 'Elephant', emoji: '🐘', binKey: 'animal', color: Color(0xFF10B981)),
    _SortItem(name: 'Bunny', emoji: '🐰', binKey: 'animal', color: Color(0xFF10B981)),
    _SortItem(name: 'Panda', emoji: '🐼', binKey: 'animal', color: Color(0xFF10B981)),
    _SortItem(name: 'School Bus', emoji: '🚌', binKey: 'vehicle', color: Color(0xFF3B82F6)),
    _SortItem(name: 'Airplane', emoji: '✈️', binKey: 'vehicle', color: Color(0xFF3B82F6)),
    _SortItem(name: 'Train', emoji: '🚂', binKey: 'vehicle', color: Color(0xFF3B82F6)),
    _SortItem(name: 'Bicycle', emoji: '🚲', binKey: 'vehicle', color: Color(0xFF3B82F6)),
    _SortItem(name: 'Mango', emoji: '🥭', binKey: 'fruit', color: Color(0xFFEC4899)),
    _SortItem(name: 'Watermelon', emoji: '🍉', binKey: 'fruit', color: Color(0xFFEC4899)),
    _SortItem(name: 'Grapes', emoji: '🍇', binKey: 'fruit', color: Color(0xFFEC4899)),
    _SortItem(name: 'Banana', emoji: '🍌', binKey: 'fruit', color: Color(0xFFEC4899)),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _setupRound();
  }

  void _setupRound() {
    _isAnimatingOut = false;

    if (_mode == SortingMode.colors) {
      final chosen = _colorItems[_rand.nextInt(_colorItems.length)];
      _currentItem = chosen;
      // Show 3 color bins including the correct one
      final correctBin = _colorBins.firstWhere((b) => b.key == chosen.binKey);
      final others = _colorBins.where((b) => b.key != chosen.binKey).toList()..shuffle(_rand);
      _bins = [correctBin, others[0], others[1]]..shuffle(_rand);
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) KidVoiceService.to.speak("Sort the ${chosen.name} by color!");
      });
    } else if (_mode == SortingMode.size) {
      final subj = _sizeSubjectPool[_rand.nextInt(_sizeSubjectPool.length)];
      final sizes = [
        {'key': 'small', 'label': 'Tiny', 'scale': 0.55},
        {'key': 'medium', 'label': 'Medium', 'scale': 0.95},
        {'key': 'big', 'label': 'Giant', 'scale': 1.40},
      ];
      final picked = sizes[_rand.nextInt(sizes.length)];
      _currentItem = _SortItem(
        name: "${picked['label']} ${subj['name']}",
        emoji: subj['emoji']!,
        binKey: picked['key'] as String,
        color: AppColors.primary,
        scale: picked['scale'] as double,
      );
      _bins = _sizeBins;
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) KidVoiceService.to.speak("Is this ${picked['label']}? Put it in ${picked['key']}!");
      });
    } else {
      final chosen = _categoryItems[_rand.nextInt(_categoryItems.length)];
      _currentItem = chosen;
      _bins = _categoryBins;
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) KidVoiceService.to.speak("Where does ${chosen.name} belong?");
      });
    }

    setState(() {});
  }

  void _onDroppedToBin(_SortBin bin) {
    if (_isAnimatingOut) return;

    if (bin.key == _currentItem.binKey) {
      setState(() {
        _isAnimatingOut = true;
        _score += 10;
      });
      HapticUtil.medium();
      AudioService.to.playStar();
      _confetti.play();
      KidVoiceService.to.speak("Great! ${bin.label}!");

      ProgressService.to.addCoins(3);
      SkillMasteryService.to.recordAttempt(
        skillId: 'sort_${_mode.name}',
        category: 'logic',
        title: 'Sorting: ${bin.label}',
        isCorrect: true,
      );

      Future.delayed(const Duration(milliseconds: 950), () {
        if (!mounted) return;
        if (_round + 1 < _totalRounds) {
          _round++;
          _setupRound();
        } else {
          _finishSession();
        }
      });
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Oops! Try another basket!");
    }
  }

  void _finishSession() {
    ProgressService.to.incrementMiniGamesPlayed();
    ProgressService.to.updateGameHighScore('sorting_mania', _score);
    ProgressService.to.addStar();
    ProgressService.to.addXP(25);
    ProgressService.to.addCoins(15);

    GameRewardDialog.show(
      context,
      title: "Sorting Champion! 🎉",
      subtitle: "You sorted every item cleanly!",
      emoji: "🧺",
      coinsEarned: 15,
      starsEarned: 1,
      onPlayAgain: () {
        _round = 0;
        _score = 0;
        _setupRound();
      },
    );
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: "Sorting Mania 🧺",
                  gradient: AppColors.colorsShapesGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      "${_round + 1}/$_totalRounds",
                      style: const TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),

                // Mode Switcher Bar (Colors / Size / Categories)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Row(
                    children: [
                      _modeTab("🎨 Colors", SortingMode.colors),
                      _modeTab("📏 Sizes", SortingMode.size),
                      _modeTab("📦 Groups", SortingMode.category),
                    ],
                  ),
                ),

                // Active Draggable Item Stage
                Expanded(
                  flex: 5,
                  child: Center(
                    child: _buildItemStage(),
                  ),
                ),

                // Hint text
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "⬇️ Drag to the matching basket OR tap a basket! ⬇️",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Sorting Baskets Row
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                    child: Row(
                      children: _bins.map((bin) => Expanded(child: _buildBin(bin))).toList(),
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab(String label, SortingMode mode) {
    final active = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_mode == mode) return;
          HapticUtil.selection();
          setState(() {
            _mode = mode;
            _round = 0;
            _score = 0;
          });
          _setupRound();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemStage() {
    final emojiFontSize = 72.0 * _currentItem.scale;

    final itemCard = Container(
      width: 210,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: _currentItem.color.withValues(alpha: 0.4), width: 3),
        boxShadow: AppColors.clayShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 112,
            child: Center(
              child: Text(
                _currentItem.emoji,
                style: TextStyle(fontSize: emojiFontSize),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentItem.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 20,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );

    if (_isAnimatingOut) {
      return const Text("🌟", style: TextStyle(fontSize: 80))
          .animate()
          .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut, duration: 400.ms);
    }

    return Draggable<_SortItem>(
      data: _currentItem,
      onDragStarted: () => HapticUtil.light(),
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.08,
          child: Text(_currentItem.emoji, style: TextStyle(fontSize: emojiFontSize)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: itemCard),
      child: GestureDetector(
        onTap: () {
          HapticUtil.light();
          KidVoiceService.to.speak(_currentItem.name);
        },
        child: itemCard
            .animate(key: ValueKey("${_mode.name}_$_round"))
            .scale(begin: const Offset(0.75, 0.75), curve: Curves.elasticOut, duration: 400.ms),
      ),
    );
  }

  Widget _buildBin(_SortBin bin) {
    return DragTarget<_SortItem>(
      onAcceptWithDetails: (_) => _onDroppedToBin(bin),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return GestureDetector(
          onTap: () => _onDroppedToBin(bin),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            decoration: BoxDecoration(
              color: isHovering ? bin.bgColor : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isHovering ? bin.color : bin.color.withValues(alpha: 0.45),
                width: isHovering ? 3.5 : 2,
              ),
              boxShadow: AppColors.clayShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: bin.bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(bin.icon, style: const TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  bin.label,
                  style: TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 16,
                    color: bin.color,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  "🧺",
                  style: TextStyle(fontSize: 18),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
