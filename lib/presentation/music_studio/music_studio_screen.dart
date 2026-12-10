import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/magical_living_background.dart';
import '../shared/widgets/game_reward_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/ad_service.dart';
import '../../services/audio_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';

class _PianoKey {
  final String note;
  final String solfege;
  final Color color;
  final double heightFactor;

  const _PianoKey({
    required this.note,
    required this.solfege,
    required this.color,
    required this.heightFactor,
  });
}

class _PlaySong {
  final String id;
  final String title;
  final String emoji;
  final List<String> notes;

  const _PlaySong({
    required this.id,
    required this.title,
    required this.emoji,
    required this.notes,
  });
}

class _AnimalSoundTile {
  final String name;
  final String emoji;
  final String soundText;
  final String note;
  final Color bgColor;
  final Color accent;

  const _AnimalSoundTile({
    required this.name,
    required this.emoji,
    required this.soundText,
    required this.note,
    required this.bgColor,
    required this.accent,
  });
}

/// RV AppStudios Inspired Musical Xylophone, Play-Along Songs & Animal Band Studio.
class MusicStudioScreen extends StatefulWidget {
  const MusicStudioScreen({super.key});

  @override
  State<MusicStudioScreen> createState() => _MusicStudioScreenState();
}

class _MusicStudioScreenState extends State<MusicStudioScreen> {
  late ConfettiController _confetti;

  /// 0 = Rainbow Xylophone, 1 = Play Along Songs, 2 = Animal Band
  int _mode = 0;
  int _songIndex = 0;
  int _songStep = 0;
  int _freeNotesTapped = 0;
  String? _activeKeyNote;
  String? _activeAnimalName;
  final Map<String, GlobalKey> _noteKeys = {};
  final Map<String, GlobalKey> _songKeys = {};

  void _scrollToKey(GlobalKey? key) {
    final ctx = key?.currentContext;
    if (ctx == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || key?.currentContext == null) return;
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        alignment: 0.5,
      );
    });
  }

  static const List<_PianoKey> _keys = [
    _PianoKey(note: 'C4', solfege: 'Do', color: Color(0xFFEF4444), heightFactor: 1.00),
    _PianoKey(note: 'D4', solfege: 'Re', color: Color(0xFFF97316), heightFactor: 0.94),
    _PianoKey(note: 'E4', solfege: 'Mi', color: Color(0xFFEAB308), heightFactor: 0.88),
    _PianoKey(note: 'F4', solfege: 'Fa', color: Color(0xFF22C55E), heightFactor: 0.82),
    _PianoKey(note: 'G4', solfege: 'Sol', color: Color(0xFF06B6D4), heightFactor: 0.76),
    _PianoKey(note: 'A4', solfege: 'La', color: Color(0xFF3B82F6), heightFactor: 0.70),
    _PianoKey(note: 'B4', solfege: 'Ti', color: Color(0xFF8B5CF6), heightFactor: 0.64),
    _PianoKey(note: 'C5', solfege: 'Do+', color: Color(0xFFEC4899), heightFactor: 0.58),
  ];

  static const List<_PlaySong> _songs = [
    _PlaySong(
      id: 'twinkle',
      title: 'Twinkle Twinkle',
      emoji: '🎶',
      notes: [
        'C4', 'C4', 'G4', 'G4', 'A4', 'A4', 'G4',
        'F4', 'F4', 'E4', 'E4', 'D4', 'D4', 'C4',
      ],
    ),
    _PlaySong(
      id: 'mary_lamb',
      title: 'Mary Had a Lamb',
      emoji: '🐑',
      notes: [
        'E4', 'D4', 'C4', 'D4', 'E4', 'E4', 'E4',
        'D4', 'D4', 'D4', 'E4', 'G4', 'G4',
      ],
    ),
    _PlaySong(
      id: 'happy_bday',
      title: 'Happy Birthday',
      emoji: '🎂',
      notes: [
        'C4', 'C4', 'D4', 'C4', 'F4', 'E4',
        'C4', 'C4', 'D4', 'C4', 'G4', 'F4',
      ],
    ),
  ];

  static const List<_AnimalSoundTile> _animals = [
    _AnimalSoundTile(
      name: 'Cow',
      emoji: '🐮',
      soundText: 'Cow says Moo! Moo!',
      note: 'C4',
      bgColor: Color(0xFFE0F2FE),
      accent: Color(0xFF0284C7),
    ),
    _AnimalSoundTile(
      name: 'Cat',
      emoji: '🐱',
      soundText: 'Cat says Meow! Meow!',
      note: 'E4',
      bgColor: Color(0xFFFCE7F3),
      accent: Color(0xFFDB2777),
    ),
    _AnimalSoundTile(
      name: 'Dog',
      emoji: '🐶',
      soundText: 'Dog says Woof! Woof!',
      note: 'D4',
      bgColor: Color(0xFFFEF3C7),
      accent: Color(0xFFD97706),
    ),
    _AnimalSoundTile(
      name: 'Duck',
      emoji: '🦆',
      soundText: 'Duck says Quack! Quack!',
      note: 'G4',
      bgColor: Color(0xFFDCFCE7),
      accent: Color(0xFF16A34A),
    ),
    _AnimalSoundTile(
      name: 'Lion',
      emoji: '🦁',
      soundText: 'Lion says Roar!',
      note: 'F4',
      bgColor: Color(0xFFFFEDD5),
      accent: Color(0xFFEA580C),
    ),
    _AnimalSoundTile(
      name: 'Frog',
      emoji: '🐸',
      soundText: 'Frog says Ribbit! Ribbit!',
      note: 'A4',
      bgColor: Color(0xFFD1FAE5),
      accent: Color(0xFF059669),
    ),
    _AnimalSoundTile(
      name: 'Sheep',
      emoji: '🐑',
      soundText: 'Sheep says Baa! Baa!',
      note: 'B4',
      bgColor: Color(0xFFEDE9FE),
      accent: Color(0xFF7C3AED),
    ),
    _AnimalSoundTile(
      name: 'Elephant',
      emoji: '🐘',
      soundText: 'Elephant goes Trumpet!',
      note: 'C5',
      bgColor: Color(0xFFF1F5F9),
      accent: Color(0xFF475569),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidVoiceService.to.speak("Let's make music together!");
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _onTapKey(_PianoKey key) {
    HapticUtil.light();
    AudioService.to.playNote(key.note);
    ProgressService.to.incrementMusicNotes();

    setState(() => _activeKeyNote = key.note);
    _scrollToKey(_noteKeys[key.note]);
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted && _activeKeyNote == key.note) {
        setState(() => _activeKeyNote = null);
      }
    });

    if (_mode == 0) {
      _freeNotesTapped++;
      if (_freeNotesTapped % 12 == 0) {
        AudioService.to.playStar();
        _confetti.play();
      }
      return;
    }

    if (_mode == 1) {
      final song = _songs[_songIndex];
      final expectedNote = song.notes[_songStep];
      if (key.note == expectedNote) {
        if (_songStep + 1 >= song.notes.length) {
          _confetti.play();
          AudioService.to.playBadgeUnlock();
          ProgressService.to.addStar();
          SkillMasteryService.to.recordAttempt(
            skillId: 'music_${song.id}',
            category: 'music',
            title: song.title,
            isCorrect: true,
          );
          GameRewardDialog.show(
            context,
            title: "Bravo Maestro! 🎵",
            subtitle: "You played ${song.title}!",
            emoji: song.emoji,
            onPlayAgain: () {
              setState(() => _songStep = 0);
              _scrollToKey(_noteKeys[_songs[_songIndex].notes.first]);
            },
          );
        } else {
          setState(() => _songStep++);
          _scrollToKey(_noteKeys[song.notes[_songStep]]);
        }
      } else {
        AudioService.to.playSoftOops();
      }
    }
  }

  void _onTapAnimal(_AnimalSoundTile tile) {
    HapticUtil.medium();
    AudioService.to.playNote(tile.note);
    KidVoiceService.to.speak(tile.soundText);
    ProgressService.to.incrementMusicNotes();

    setState(() => _activeAnimalName = tile.name);
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted && _activeAnimalName == tile.name) {
        setState(() => _activeAnimalName = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = _songs[_songIndex];
    final targetNote = _mode == 1 ? currentSong.notes[_songStep] : null;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: "Music Studio 🎹",
                  gradient: AppColors.musicGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      "🎵 Kid Band",
                      style: TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),

                // Mode Switcher Pills
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      _modeTab(0, "🌈 Xylophone"),
                      const SizedBox(width: 8),
                      _modeTab(1, "🎶 Songs"),
                      const SizedBox(width: 8),
                      _modeTab(2, "🐮 Animals"),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: _mode == 2
                      ? _buildAnimalBandGrid()
                      : _buildXylophoneSection(currentSong, targetNote),
                ),
              ],
            ),

            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppColors.coral,
                  AppColors.gold,
                  AppColors.mint,
                  AppColors.skyBlue,
                  Colors.pinkAccent,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab(int idx, String label) {
    final selected = _mode == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticUtil.light();
          AudioService.to.playTap();
          setState(() {
            _mode = idx;
            _songStep = 0;
          });
          if (idx == 1) {
            KidVoiceService.to.speak("Follow the glowing bar!");
            _scrollToKey(_noteKeys[_songs[_songIndex].notes.first]);
          } else if (idx == 2) {
            KidVoiceService.to.speak("Tap an animal to hear them sing!");
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? Colors.white : Colors.white.withValues(alpha: 0.35),
            ),
            boxShadow: selected ? AppColors.clayShadow : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 13,
                color: selected ? AppColors.primary : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildXylophoneSection(_PlaySong currentSong, String? targetNote) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
      child: Column(
        children: [
          if (_mode == 1) ...[
            // Song selector strip
            SizedBox(
              height: 44,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(_songs.length, (idx) {
                    final s = _songs[idx];
                    final active = idx == _songIndex;
                    final songKey = _songKeys.putIfAbsent(s.id, () => GlobalKey());
                    return GestureDetector(
                      key: songKey,
                      onTap: () {
                        HapticUtil.light();
                        setState(() {
                          _songIndex = idx;
                          _songStep = 0;
                        });
                        _scrollToKey(songKey);
                        _scrollToKey(_noteKeys[s.notes.first]);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: active ? AppColors.gold : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppColors.softShadow,
                        ),
                        child: Row(
                          children: [
                            Text(s.emoji, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(
                              s.title,
                              style: const TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Note progress chips
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.clayShadow,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${currentSong.emoji} ${currentSong.title}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Step ${_songStep + 1}/${currentSong.notes.length}",
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_songStep + 1) / currentSong.notes.length,
                      minHeight: 8,
                      backgroundColor: AppColors.pastelLavender,
                      valueColor: const AlwaysStoppedAnimation(AppColors.mint),
                    ),
                  ),
                ],
              ),
            ),
          ] else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.clayShadow,
              ),
              child: const Row(
                children: [
                  Text("🥁", style: TextStyle(fontSize: 28)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tap the Rainbow Bars!",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          "Compose your own joyful rainbow melody! 🎶",
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Vertical Stacked Rainbow Xylophone Bars (widest Do at top -> shortest Do+ at bottom)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppColors.clayShadow,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: _keys.map((key) {
                    final isPressed = _activeKeyNote == key.note;
                    final isTarget = targetNote == key.note;
                    final barKey = _noteKeys.putIfAbsent(key.note, () => GlobalKey());

                    return Padding(
                      key: barKey,
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: GestureDetector(
                        onTap: () => _onTapKey(key),
                        child: AnimatedScale(
                          scale: isPressed ? 0.95 : (isTarget ? 1.03 : 1.0),
                          duration: const Duration(milliseconds: 120),
                          child: Align(
                            alignment: Alignment.center,
                            child: FractionallySizedBox(
                              widthFactor: key.heightFactor,
                              child: Container(
                                height: 52,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      key.color.withValues(alpha: 0.88),
                                      key.color,
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: isTarget
                                      ? Border.all(color: AppColors.gold, width: 3.5)
                                      : Border.all(
                                          color: Colors.white.withValues(alpha: 0.65),
                                          width: 2,
                                        ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isTarget
                                          ? AppColors.gold.withValues(alpha: 0.7)
                                          : key.color.withValues(alpha: 0.35),
                                      blurRadius: isTarget ? 14 : 6,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: isTarget
                                            ? AppColors.gold
                                            : Colors.white.withValues(alpha: 0.8),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (isTarget) ...[
                                              const Text("👉", style: TextStyle(fontSize: 18))
                                                  .animate(onPlay: (c) => c.repeat(reverse: true))
                                                  .moveX(begin: -3, end: 3, duration: 400.ms),
                                              const SizedBox(width: 8),
                                            ],
                                            Text(
                                              key.solfege,
                                              style: const TextStyle(
                                                fontFamily: 'FredokaOne',
                                                fontSize: 17,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(alpha: 0.22),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                key.note,
                                                style: const TextStyle(
                                                  fontFamily: 'Nunito',
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: isTarget
                                            ? AppColors.gold
                                            : Colors.white.withValues(alpha: 0.8),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimalBandGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.08,
      ),
      itemCount: _animals.length,
      itemBuilder: (_, idx) {
        final item = _animals[idx];
        final isActive = _activeAnimalName == item.name;
        return GestureDetector(
          onTap: () => _onTapAnimal(item),
          child: AnimatedScale(
            scale: isActive ? 0.93 : 1.0,
            duration: const Duration(milliseconds: 140),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isActive ? item.accent : Colors.transparent,
                  width: 3,
                ),
                boxShadow: AppColors.clayShadow,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: item.bgColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 17,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.bgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "🎵 Note ${item.note}",
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        color: item.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
