import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

class _ShadowItem {
  final String name;
  final String emoji;
  final Color accent;
  bool matched;

  _ShadowItem({
    required this.name,
    required this.emoji,
    required this.accent,
    this.matched = false,
  });
}

/// Bimi Boo Inspired Shadow & Silhouette Match Game.
/// Supports BOTH Drag-and-Drop and 2-Tap Accessibility (tap object, then tap shadow) for toddlers.
class ShadowMatchGame extends StatefulWidget {
  const ShadowMatchGame({super.key});

  @override
  State<ShadowMatchGame> createState() => _ShadowMatchGameState();
}

class _ShadowMatchGameState extends State<ShadowMatchGame> {
  final _rand = Random();
  late ConfettiController _confetti;

  int _round = 0;
  final int _totalRounds = 10;
  int _score = 0;
  int _matchedInRound = 0;
  String? _selectedName; // For tap-to-match toddler support

  late List<_ShadowItem> _sourceItems;
  late List<_ShadowItem> _targetShadows;
  late String _themeTitle;

  static const List<Map<String, dynamic>> _themes = [
    {
      'title': 'Safari Animals 🦁',
      'items': [
        {'name': 'Lion', 'emoji': '🦁', 'color': 0xFFF59E0B},
        {'name': 'Elephant', 'emoji': '🐘', 'color': 0xFF3B82F6},
        {'name': 'Giraffe', 'emoji': '🦒', 'color': 0xFFD97706},
        {'name': 'Monkey', 'emoji': '🐒', 'color': 0xFF10B981},
      ],
    },
    {
      'title': 'Zooming Vehicles 🚀',
      'items': [
        {'name': 'Rocket', 'emoji': '🚀', 'color': 0xFF6366F1},
        {'name': 'Car', 'emoji': '🚗', 'color': 0xFFEF4444},
        {'name': 'Airplane', 'emoji': '✈️', 'color': 0xFF0EA5E9},
        {'name': 'Train', 'emoji': '🚂', 'color': 0xFF10B981},
      ],
    },
    {
      'title': 'Yummy Fruits 🍎',
      'items': [
        {'name': 'Apple', 'emoji': '🍎', 'color': 0xFFEF4444},
        {'name': 'Banana', 'emoji': '🍌', 'color': 0xFFEAB308},
        {'name': 'Grapes', 'emoji': '🍇', 'color': 0xFF8B5CF6},
        {'name': 'Pineapple', 'emoji': '🍍', 'color': 0xFFF97316},
      ],
    },
    {
      'title': 'Ocean Friends 🐳',
      'items': [
        {'name': 'Whale', 'emoji': '🐳', 'color': 0xFF0EA5E9},
        {'name': 'Octopus', 'emoji': '🐙', 'color': 0xFFEC4899},
        {'name': 'Crab', 'emoji': '🦀', 'color': 0xFFEF4444},
        {'name': 'Turtle', 'emoji': '🐢', 'color': 0xFF22C55E},
      ],
    },
    {
      'title': 'Dino World 🦖',
      'items': [
        {'name': 'T-Rex', 'emoji': '🦖', 'color': 0xFF16A34A},
        {'name': 'Long Dino', 'emoji': '🦕', 'color': 0xFF0284C7},
        {'name': 'Volcano', 'emoji': '🌋', 'color': 0xFFDC2626},
        {'name': 'Egg', 'emoji': '🥚', 'color': 0xFFF59E0B},
      ],
    },
    {
      'title': 'Farmyard Friends 🐄',
      'items': [
        {'name': 'Cow', 'emoji': '🐄', 'color': 0xFF0284C7},
        {'name': 'Rooster', 'emoji': '🐓', 'color': 0xFFEF4444},
        {'name': 'Pig', 'emoji': '🐖', 'color': 0xFFEC4899},
        {'name': 'Sheep', 'emoji': '🐑', 'color': 0xFF8B5CF6},
      ],
    },
    {
      'title': 'Space Explorer 🪐',
      'items': [
        {'name': 'Saturn', 'emoji': '🪐', 'color': 0xFFD97706},
        {'name': 'Spaceship', 'emoji': '🛸', 'color': 0xFF06B6D4},
        {'name': 'Astronaut', 'emoji': '👨‍🚀', 'color': 0xFF6366F1},
        {'name': 'Moon', 'emoji': '🌙', 'color': 0xFFEAB308},
      ],
    },
    {
      'title': 'Garden Wings 🦋',
      'items': [
        {'name': 'Butterfly', 'emoji': '🦋', 'color': 0xFFEC4899},
        {'name': 'Owl', 'emoji': '🦉', 'color': 0xFF92400E},
        {'name': 'Snail', 'emoji': '🐌', 'color': 0xFF10B981},
        {'name': 'Bee', 'emoji': '🐝', 'color': 0xFFF59E0B},
      ],
    },
    {
      'title': 'Music Band 🎸',
      'items': [
        {'name': 'Guitar', 'emoji': '🎸', 'color': 0xFFEF4444},
        {'name': 'Drum', 'emoji': '🥁', 'color': 0xFF3B82F6},
        {'name': 'Trumpet', 'emoji': '🎺', 'color': 0xFFD97706},
        {'name': 'Piano', 'emoji': '🎹', 'color': 0xFF7C3AED},
      ],
    },
    {
      'title': 'Playtime Toys 🧸',
      'items': [
        {'name': 'Bicycle', 'emoji': '🚲', 'color': 0xFF0EA5E9},
        {'name': 'Kite', 'emoji': '🪁', 'color': 0xFFEC4899},
        {'name': 'Teddy Bear', 'emoji': '🧸', 'color': 0xFFD97706},
        {'name': 'Ball', 'emoji': '⚽', 'color': 0xFF16A34A},
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _loadRound(0);
  }

  void _loadRound(int roundIndex) {
    final theme = _themes[roundIndex % _themes.length];
    _themeTitle = theme['title'] as String;
    final raw = (theme['items'] as List<Map<String, dynamic>>);

    _sourceItems = raw
        .map((e) => _ShadowItem(
              name: e['name'] as String,
              emoji: e['emoji'] as String,
              accent: Color(e['color'] as int),
            ))
        .toList();

    _targetShadows = raw
        .map((e) => _ShadowItem(
              name: e['name'] as String,
              emoji: e['emoji'] as String,
              accent: Color(e['color'] as int),
            ))
        .toList()
      ..shuffle(_rand);

    _round = roundIndex;
    _matchedInRound = 0;
    _selectedName = null;

    setState(() {});
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        KidVoiceService.to.speak("Match each picture to its shadow!");
      }
    });
  }

  void _handleMatch(String itemName, _ShadowItem target) {
    if (target.matched) return;

    if (itemName == target.name) {
      HapticUtil.medium();
      AudioService.to.playStar();
      KidVoiceService.to.speak("Yes! ${target.name}!");

      setState(() {
        target.matched = true;
        for (final s in _sourceItems) {
          if (s.name == itemName) s.matched = true;
        }
        _matchedInRound++;
        _score += 10;
        _selectedName = null;
      });

      SkillMasteryService.to.recordAttempt(
        skillId: 'shadow_${target.name.toLowerCase()}',
        category: 'logic',
        title: 'Shadow: ${target.name}',
        isCorrect: true,
      );

      if (_matchedInRound >= _targetShadows.length) {
        _confetti.play();
        ProgressService.to.addCoins(5);
        Future.delayed(const Duration(milliseconds: 1100), () {
          if (!mounted) return;
          if (_round + 1 < _totalRounds) {
            _loadRound(_round + 1);
          } else {
            _finishGame();
          }
        });
      }
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Try another shadow!");
      setState(() => _selectedName = null);
    }
  }

  void _finishGame() {
    ProgressService.to.incrementMiniGamesPlayed();
    ProgressService.to.updateGameHighScore('shadow_match', _score);
    ProgressService.to.addStar();
    ProgressService.to.addXP(30);
    ProgressService.to.addCoins(20);

    GameRewardDialog.show(
      context,
      title: "Shadow Master! 🕵️‍♂️",
      subtitle: "You matched every silhouette puzzle!",
      emoji: "🦁",
      coinsEarned: 20,
      starsEarned: 1,
      onPlayAgain: () {
        _score = 0;
        _loadRound(0);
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
                  title: "Shadow Match 🔍",
                  gradient: AppColors.animalsGradient,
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

                // Theme & Instruction Card
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.clayShadow,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _themeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 17,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              "Drag OR tap object → tap its shadow!",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.pastelMint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "🎯 $_matchedInRound/4",
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15,
                            color: AppColors.mint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Game Board: Left Column (Pictures) <-> Right Column (Shadows)
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          // Left: Colorful Items
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: _sourceItems.map((item) => _buildDraggableItem(item)).toList(),
                            ),
                          ),
                          const SizedBox(width: 22),
                          // Right: Dark Silhouette Shadows
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: _targetShadows.map((shadow) => _buildShadowTarget(shadow)).toList(),
                            ),
                          ),
                        ],
                      ),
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
                numberOfParticles: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraggableItem(_ShadowItem item) {
    if (item.matched) {
      return Container(
        height: 98,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
        ),
        child: const Center(
          child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 32),
        ),
      );
    }

    final isSelected = _selectedName == item.name;
    final card = GestureDetector(
      onTap: () {
        HapticUtil.light();
        AudioService.to.playTap();
        KidVoiceService.to.speak(item.name);
        setState(() => _selectedName = item.name);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 98,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.gold : item.accent.withValues(alpha: 0.45),
            width: isSelected ? 3.5 : 2,
          ),
          boxShadow: AppColors.clayShadow,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(height: 2),
              Text(
                item.name,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: item.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Draggable<String>(
      data: item.name,
      onDragStarted: () {
        HapticUtil.light();
        setState(() => _selectedName = item.name);
      },
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: AppColors.clayShadow,
          ),
          child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 52))),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: card),
      child: card.animate().scale(begin: const Offset(0.9, 0.9), duration: 250.ms),
    );
  }

  Widget _buildShadowTarget(_ShadowItem target) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !target.matched,
      onAcceptWithDetails: (details) => _handleMatch(details.data, target),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return GestureDetector(
          onTap: () {
            if (_selectedName != null && !target.matched) {
              _handleMatch(_selectedName!, target);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 98,
            decoration: BoxDecoration(
              color: target.matched
                  ? AppColors.pastelMint
                  : isHovering
                      ? AppColors.pastelYellow
                      : Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: target.matched
                    ? AppColors.mint
                    : isHovering
                        ? AppColors.gold
                        : const Color(0xFFD1D5DB),
                width: isHovering || target.matched ? 3 : 2,
              ),
              boxShadow: AppColors.softShadow,
            ),
            child: Center(
              child: target.matched
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(target.emoji, style: const TextStyle(fontSize: 44)),
                        Text(
                          target.name,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.mintAccent,
                          ),
                        ),
                      ],
                    ).animate().scale(begin: const Offset(0.6, 0.6), curve: Curves.elasticOut, duration: 400.ms)
                  : ColorFiltered(
                      // True silhouette cutout using SrcIn dark tint
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF1E1B4B),
                        BlendMode.srcIn,
                      ),
                      child: Opacity(
                        opacity: 0.85,
                        child: Text(target.emoji, style: const TextStyle(fontSize: 48)),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
