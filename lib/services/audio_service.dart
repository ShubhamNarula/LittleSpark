import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';

class AudioService extends GetxService {
  static AudioService get to => Get.find();

  late AudioPlayer _tapPlayer;
  late AudioPlayer _starPlayer;
  late AudioPlayer _bgPlayer;
  late AudioPlayer _comboPlayer;
  late AudioPlayer _badgePlayer;

  final double _bgmVolume = 0.35;
  bool _isBgmMuted = false;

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
    return this;
  }

  void playTap() {
    try {
      _tapPlayer.seek(Duration.zero).then((_) => _tapPlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void playButtonTap() => playTap();

  void playStar() {
    try {
      _starPlayer.seek(Duration.zero).then((_) => _starPlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void playBadgeUnlock() {
    try {
      _badgePlayer.seek(Duration.zero).then((_) => _badgePlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void playCombo() {
    try {
      _comboPlayer.seek(Duration.zero).then((_) => _comboPlayer.play()).catchError((_) {});
    } catch (_) {}
  }

  void duckBgMusic(bool duck) {
    try {
      if (_isBgmMuted) return;
      if (duck) {
        _bgPlayer.setVolume(_bgmVolume * 0.15);
      } else {
        _bgPlayer.setVolume(_bgmVolume);
      }
    } catch (_) {}
  }

  void startBgMusic() {
    try {
      if (!_isBgmMuted) {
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
    _isBgmMuted = muted;
    if (muted) {
      stopBgMusic();
    } else {
      startBgMusic();
    }
  }

  @override
  void onClose() {
    _tapPlayer.dispose();
    _starPlayer.dispose();
    _bgPlayer.dispose();
    _comboPlayer.dispose();
    _badgePlayer.dispose();
    super.onClose();
  }
}
