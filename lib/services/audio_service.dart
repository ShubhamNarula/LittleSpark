import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../core/utils/sound_synth.dart';

class AudioService extends GetxService {
  static AudioService get to => Get.find();

  late AudioPlayer _tapPlayer;
  late AudioPlayer _starPlayer;
  late AudioPlayer _bgPlayer;
  late AudioPlayer _comboPlayer;
  late AudioPlayer _badgePlayer;

  final Map<String, AudioPlayer> _synthPlayers = {};
  Map<String, String> _synthPaths = {};

  final double _bgmVolume = 0.30;
  final RxBool isBgmMuted = false.obs;
  final RxBool isSfxMuted = false.obs;

  Future<AudioService> init() async {
    _tapPlayer = AudioPlayer();
    _starPlayer = AudioPlayer();
    _bgPlayer = AudioPlayer();
    _comboPlayer = AudioPlayer();
    _badgePlayer = AudioPlayer();

    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}

    // Preload audio assets so they trigger with zero latency
    try {
      await _tapPlayer.setAsset('assets/audio/slice.wav');
    } catch (_) {}

    try {
      await _starPlayer.setAsset('assets/audio/success.wav');
    } catch (_) {}

    try {
      await _comboPlayer.setAsset('assets/audio/success.wav');
    } catch (_) {}

    try {
      await _badgePlayer.setAsset('assets/audio/completion.wav');
    } catch (_) {}

    try {
      await _bgPlayer.setAsset('assets/audio/bgm.mp3');
      await _bgPlayer.setLoopMode(LoopMode.one);
      await _bgPlayer.setVolume(_bgmVolume);
    } catch (_) {}

    // Prepare offline synthesized musical notes & extra SFX in background
    _initSynthBank();

    return this;
  }

  Future<void> _initSynthBank() async {
    try {
      _synthPaths = await SoundSynth.prepareOfflineSounds();
      for (final entry in _synthPaths.entries) {
        final player = AudioPlayer();
        await player.setFilePath(entry.value);
        _synthPlayers[entry.key] = player;
      }
    } catch (_) {}
  }

  void _playSynth(String key) {
    if (isSfxMuted.value) return;
    try {
      final player = _synthPlayers[key];
      if (player != null) {
        player.seek(Duration.zero).then((_) => player.play()).catchError((_) {});
      }
    } catch (_) {}
  }

  /// Play musical xylophone / piano note ('C4', 'D4', 'E4', 'F4', 'G4', 'A4', 'B4', 'C5')
  void playNote(String noteName) {
    _playSynth(noteName);
  }

  void playPop() {
    if (_synthPlayers.containsKey('bubble_pop')) {
      _playSynth('bubble_pop');
    } else {
      playTap();
    }
  }

  void playSoftOops() {
    if (_synthPlayers.containsKey('soft_oops')) {
      _playSynth('soft_oops');
    } else {
      playTap();
    }
  }

  void playEggCrack() {
    if (_synthPlayers.containsKey('egg_crack')) {
      _playSynth('egg_crack');
    } else {
      playTap();
    }
  }

  void playTap() {
    if (isSfxMuted.value) return;
    try {
      _tapPlayer.seek(Duration.zero).then((_) => _tapPlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void playStar() {
    if (isSfxMuted.value) return;
    try {
      _starPlayer.seek(Duration.zero).then((_) => _starPlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void playBadgeUnlock() {
    if (isSfxMuted.value) return;
    try {
      _badgePlayer.seek(Duration.zero).then((_) => _badgePlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void playCombo() {
    if (isSfxMuted.value) return;
    try {
      _comboPlayer.seek(Duration.zero).then((_) => _comboPlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void duckBgMusic(bool duck) {
    try {
      if (isBgmMuted.value) return;
      if (duck) {
        _bgPlayer.setVolume(_bgmVolume * 0.15);
      } else {
        _bgPlayer.setVolume(_bgmVolume);
      }
    } catch (_) {}
  }

  void startBgMusic() {
    try {
      if (!isBgmMuted.value) {
        _bgPlayer.play().catchError((_) {});
      }
    } catch (_) {}
  }

  void stopBgMusic() {
    try {
      _bgPlayer.stop();
    } catch (_) {}
  }

  void setBgmMuted(bool muted) {
    isBgmMuted.value = muted;
    if (muted) {
      stopBgMusic();
    } else {
      startBgMusic();
    }
  }

  void setSfxMuted(bool muted) {
    isSfxMuted.value = muted;
  }

  @override
  void onClose() {
    _tapPlayer.dispose();
    _starPlayer.dispose();
    _bgPlayer.dispose();
    _comboPlayer.dispose();
    _badgePlayer.dispose();
    for (final p in _synthPlayers.values) {
      p.dispose();
    }
    _synthPlayers.clear();
    super.onClose();
  }
}
