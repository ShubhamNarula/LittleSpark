import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../../shared/widgets/gradient_app_bar.dart';
import '../../shared/widgets/magical_living_background.dart';
import '../../shared/widgets/game_reward_dialog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/ad_service.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';

enum _PopMode { freePop, letters, numbers, colors, shapes }

class _FloatingBalloon {
  final int id;
  final String label;
  final String speakLabel;
  final Color color;
  final double size;
  final double xRatio; // 0.08..0.82
  double yRatio; // starts 1.08, floats up toward -0.2
  final double speed;
  bool popped;

  _FloatingBalloon({
    required this.id,
    required this.label,
    required this.speakLabel,
    required this.color,
    required this.size,
    required this.xRatio,
    required this.yRatio,
    required this.speed,
    this.popped = false,
  });
}

/// RV AppStudios Inspired Toddler Balloon & Bubble Pop.
/// Includes Toddler Endless Free-Pop + ABC + 1-20 + Colors + Shapes target modes.
class BubblePopGame extends StatefulWidget {
  const BubblePopGame({super.key});

  @override
  State<BubblePopGame> createState() => _BubblePopGameState();
}

class _BubblePopGameState extends State<BubblePopGame> {
  final _rand = Random();
  late ConfettiController _confetti;

  _PopMode _mode = _PopMode.freePop;
  final List<_FloatingBalloon> _balloons = [];
  int _nextId = 0;

  Timer? _tickTimer;
  Timer? _spawnTimer;

  String _targetLabel = '';
  String _targetSpeak = '';
  int _poppedCount = 0;
  int _guidedProgress = 0;
  final int _guidedGoal = 8;

  static const List<Color> _palette = [
    Color(0xFFEF4444),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
  ];

  static const List<Map<String, dynamic>> _colorCatalog = [
    {'label': 'Red', 'color': Color(0xFFEF4444)},
    {'label': 'Blue', 'color': Color(0xFF3B82F6)},
    {'label': 'Green', 'color': Color(0xFF10B981)},
    {'label': 'Yellow', 'color': Color(0xFFEAB308)},
    {'label': 'Purple', 'color': Color(0xFF8B5CF6)},
    {'label': 'Orange', 'color': Color(0xFFF97316)},
  ];

  static const List<Map<String, String>> _shapeCatalog = [
    {'emoji': '⭐', 'name': 'Star'},
    {'emoji': '❤️', 'name': 'Heart'},
    {'emoji': '🔵', 'name': 'Circle'},
    {'emoji': '🔺', 'name': 'Triangle'},
    {'emoji': '🟦', 'name': 'Square'},
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    _switchMode(_PopMode.freePop, speakIntro: true);

    _tickTimer = Timer.periodic(const Duration(milliseconds: 28), (_) {
      if (!mounted) return;
      setState(() {
        for (final b in _balloons) {
          b.yRatio -= b.speed;
        }
        _balloons.removeWhere((b) => b.yRatio < -0.22 || b.popped);
      });
    });

    _spawnTimer = Timer.periodic(const Duration(milliseconds: 680), (_) {
      if (!mounted) return;
      if (_balloons.length < 9) {
        _spawnBalloon();
      }
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _spawnTimer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _switchMode(_PopMode newMode, {bool speakIntro = false}) {
    setState(() {
      _mode = newMode;
      _balloons.clear();
      _guidedProgress = 0;
    });

    if (newMode == _PopMode.freePop) {
      _targetLabel = '🎈 Free Pop!';
      _targetSpeak = 'Pop any balloon!';
      if (speakIntro) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          KidVoiceService.to.speak("Pop the colorful balloons!");
        });
      }
    } else {
      _pickNextTarget(speakPrompt: true);
    }

    for (int i = 0; i < 4; i++) {
      _spawnBalloon(initialY: 0.72 + (i * 0.14));
    }
  }

  void _pickNextTarget({bool speakPrompt = true}) {
    switch (_mode) {
      case _PopMode.freePop:
        break;
      case _PopMode.letters:
        final charCode = 65 + _rand.nextInt(26);
        final letter = String.fromCharCode(charCode);
        _targetLabel = letter;
        _targetSpeak = "Letter $letter";
        break;
      case _PopMode.numbers:
        final numVal = 1 + _rand.nextInt(20);
        _targetLabel = '$numVal';
        _targetSpeak = "Number $numVal";
        break;
      case _PopMode.colors:
        final c = _colorCatalog[_rand.nextInt(_colorCatalog.length)];
        _targetLabel = c['label'] as String;
        _targetSpeak = "${c['label']} balloon";
        break;
      case _PopMode.shapes:
        final s = _shapeCatalog[_rand.nextInt(_shapeCatalog.length)];
        _targetLabel = s['emoji']!;
        _targetSpeak = s['name']!;
        break;
    }
    if (speakPrompt) {
      KidVoiceService.to.speak("Pop $_targetSpeak!");
    }
  }

  void _spawnBalloon({double initialY = 1.06}) {
    final bool shouldForceTarget = _mode != _PopMode.freePop &&
        _balloons.where((b) => b.label == _targetLabel).length < 2 &&
        _rand.nextDouble() < 0.48;

    late String label;
    late String speakLabel;
    late Color color;

    if (_mode == _PopMode.freePop) {
      final c = _colorCatalog[_rand.nextInt(_colorCatalog.length)];
      label = '';
      speakLabel = c['label'] as String;
      color = c['color'] as Color;
    } else if (_mode == _PopMode.letters) {
      label = shouldForceTarget
          ? _targetLabel
          : String.fromCharCode(65 + _rand.nextInt(26));
      speakLabel = label;
      color = _palette[_rand.nextInt(_palette.length)];
    } else if (_mode == _PopMode.numbers) {
      label = shouldForceTarget ? _targetLabel : '${1 + _rand.nextInt(20)}';
      speakLabel = label;
      color = _palette[_rand.nextInt(_palette.length)];
    } else if (_mode == _PopMode.colors) {
      final item = shouldForceTarget
          ? _colorCatalog.firstWhere((e) => e['label'] == _targetLabel)
          : _colorCatalog[_rand.nextInt(_colorCatalog.length)];
      label = item['label'] as String;
      speakLabel = item['label'] as String;
      color = item['color'] as Color;
    } else {
      final item = shouldForceTarget
          ? _shapeCatalog.firstWhere((e) => e['emoji'] == _targetLabel)
          : _shapeCatalog[_rand.nextInt(_shapeCatalog.length)];
      label = item['emoji']!;
      speakLabel = item['name']!;
      color = _palette[_rand.nextInt(_palette.length)];
    }

    _balloons.add(
      _FloatingBalloon(
        id: _nextId++,
        label: label,
        speakLabel: speakLabel,
        color: color,
        size: 74 + _rand.nextDouble() * 20,
        xRatio: 0.08 + _rand.nextDouble() * 0.72,
        yRatio: initialY,
        speed: 0.0024 + _rand.nextDouble() * 0.0022,
      ),
    );
  }

  void _onPopBalloon(_FloatingBalloon balloon) {
    if (balloon.popped) return;

    HapticUtil.light();
    AudioService.to.playPop();

    setState(() {
      balloon.popped = true;
      _poppedCount++;
    });

    if (_mode == _PopMode.freePop) {
      KidVoiceService.to.speak(balloon.speakLabel);
      if (_poppedCount % 10 == 0) {
        ProgressService.to.addCoins(5);
        _confetti.play();
      }
      return;
    }

    if (balloon.label == _targetLabel) {
      _guidedProgress++;
      ProgressService.to.addCoins(3);
      SkillMasteryService.to.recordAttempt(
        skillId: 'pop_${_mode.name}_${balloon.speakLabel.toLowerCase()}',
        category: _mode.name,
        title: 'Pop ${balloon.speakLabel}',
        isCorrect: true,
      );

      if (_guidedProgress >= _guidedGoal) {
        _confetti.play();
        AudioService.to.playBadgeUnlock();
        ProgressService.to.incrementMiniGamesPlayed();
        ProgressService.to.addStar();
        ProgressService.to.addXP(25);
        ProgressService.to.addCoins(20);
        GameRewardDialog.show(
          context,
          title: "Pop Star Champion! 🎈",
          subtitle: "You popped every target balloon!",
          emoji: "🎈",
          coinsEarned: 20,
          starsEarned: 1,
          onPlayAgain: () => _switchMode(_mode, speakIntro: true),
        );
      } else {
        _pickNextTarget(speakPrompt: true);
      }
    } else {
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Find $_targetSpeak!");
    }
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
                  title: "Balloon Pop 🎈",
                  gradient: AppColors.rhymesGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      "🎈 $_poppedCount",
                      style: const TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),

                // Mode Pills
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    children: [
                      _modeChip(_PopMode.freePop, "🎈 Free Pop"),
                      _modeChip(_PopMode.letters, "🔤 ABC"),
                      _modeChip(_PopMode.numbers, "🔢 1–20"),
                      _modeChip(_PopMode.colors, "🎨 Colors"),
                      _modeChip(_PopMode.shapes, "🔷 Shapes"),
                    ],
                  ),
                ),

                // Target Prompt Bar
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.clayShadow,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _mode == _PopMode.freePop
                              ? "Toddler Mode: Tap any balloon to pop & hear colors!"
                              : "Pop: $_targetSpeak",
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (_mode != _PopMode.freePop)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.pastelMint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "$_guidedProgress/$_guidedGoal",
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 13,
                              color: AppColors.mint,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Balloon Playfield
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: _balloons.map((b) {
                          return Positioned(
                            key: ValueKey(b.id),
                            left: b.xRatio * (w - b.size),
                            top: b.yRatio * h,
                            child: GestureDetector(
                              onTap: () => _onPopBalloon(b),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: b.size,
                                    height: b.size * 1.12,
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0.72),
                                          b.color.withValues(alpha: 0.92),
                                          b.color,
                                        ],
                                        center: const Alignment(-0.35, -0.35),
                                        radius: 0.85,
                                      ),
                                      borderRadius: BorderRadius.circular(b.size),
                                      boxShadow: [
                                        BoxShadow(
                                          color: b.color.withValues(alpha: 0.35),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      b.label,
                                      style: TextStyle(
                                        fontFamily: 'FredokaOne',
                                        fontSize: b.label.length > 3 ? 13 : 24,
                                        color: Colors.white,
                                        shadows: const [
                                          Shadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 2,
                                    height: 22,
                                    color: Colors.white.withValues(alpha: 0.65),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),

            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: _palette,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(_PopMode mode, String title) {
    final active = _mode == mode;
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        AudioService.to.playTap();
        _switchMode(mode, speakIntro: true);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(18),
          boxShadow: active ? AppColors.softShadow : null,
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            fontFamily: 'FredokaOne',
            fontSize: 13,
            color: active ? AppColors.primary : Colors.white,
          ),
        ),
      ),
    );
  }
}
