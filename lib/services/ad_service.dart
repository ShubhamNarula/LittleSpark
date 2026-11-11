import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'audio_service.dart';

/// Central Ad Service managing Google Mobile Ads (Banner and Interstitial)
/// Configured for child-directed compliance (COPPA, GDPR-K, Google Play Families Policy).
class AdService extends GetxService {
  static AdService get to => Get.find<AdService>();

  // ── Production AdMob Unit IDs (provided by developer) ────────────
  static const String prodAppId = 'ca-app-pub-2636475604438566~7497868484';
  static const String prodBannerId = 'ca-app-pub-2636475604438566/5038246162';
  static const String prodInterstitialId = 'ca-app-pub-2636475604438566/7664409508';

  // ── Official Google Test Ad Unit IDs (protects account in debug) ───
  static const String testBannerIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String testBannerIdIOS = 'ca-app-pub-3940256099942544/2934735716';
  static const String testInterstitialIdAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String testInterstitialIdIOS = 'ca-app-pub-3940256099942544/4411468910';

  /// Set to true to test with real production IDs even in debug mode.
  /// Keep false during local development to avoid invalid traffic flags on your AdMob account.
  final RxBool forceProductionAds = false.obs;

  /// Ad enable/disable switch (e.g. for future Premium / Ad-Free unlock)
  final RxBool isAdsEnabled = true.obs;

  // ── Interstitial State ──────────────────────────────────────────
  InterstitialAd? _interstitialAd;
  bool _isInterstitialLoading = false;
  DateTime? _lastInterstitialTime;

  /// Cooldown between interstitials to avoid spamming child players (in seconds)
  final int interstitialCooldownSeconds = 60;

  bool get isPlatformSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Get Banner Ad Unit ID based on platform & debug/prod mode
  String get bannerAdUnitId {
    if (!isPlatformSupported) return '';
    if (kReleaseMode || forceProductionAds.value) {
      return prodBannerId;
    }
    return Platform.isAndroid ? testBannerIdAndroid : testBannerIdIOS;
  }

  /// Get Interstitial Ad Unit ID based on platform & debug/prod mode
  String get interstitialAdUnitId {
    if (!isPlatformSupported) return '';
    if (kReleaseMode || forceProductionAds.value) {
      return prodInterstitialId;
    }
    return Platform.isAndroid ? testInterstitialIdAndroid : testInterstitialIdIOS;
  }

  /// Initialize Mobile Ads SDK and configure Child-Directed targeting
  Future<AdService> init() async {
    if (!isPlatformSupported) {
      debugPrint('[AdService] Platform not supported for Google Mobile Ads (web/desktop). Skipping.');
      return this;
    }

    try {
      final status = await MobileAds.instance.initialize();
      debugPrint('[AdService] MobileAds initialized: ${status.adapterStatuses}');

      // Enforce Families Policy & COPPA compliance (Rated G, Child-directed treatment)
      final RequestConfiguration requestConfiguration = RequestConfiguration(
        ageRestrictedTreatment: AgeRestrictedTreatment.child,
        maxAdContentRating: MaxAdContentRating.g,
      );
      await MobileAds.instance.updateRequestConfiguration(requestConfiguration);
      debugPrint('[AdService] RequestConfiguration applied: Child-directed G rating.');

      // Preload the first interstitial ad
      loadInterstitialAd();
    } catch (e) {
      debugPrint('[AdService] Error during initialization: $e');
    }

    return this;
  }

  // ── Interstitial Ad Logic ───────────────────────────────────────

  /// Preloads a full-screen interstitial ad
  void loadInterstitialAd() {
    if (!isPlatformSupported || !isAdsEnabled.value || _isInterstitialLoading) return;
    if (_interstitialAd != null) return; // Already loaded

    _isInterstitialLoading = true;
    final adUnitId = interstitialAdUnitId;

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          debugPrint('[AdService] InterstitialAd loaded successfully.');
          _interstitialAd = ad;
          _isInterstitialLoading = false;

          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              debugPrint('[AdService] Interstitial shown.');
              _pauseAppAudio();
            },
            onAdDismissedFullScreenContent: (ad) {
              debugPrint('[AdService] Interstitial dismissed.');
              ad.dispose();
              _interstitialAd = null;
              _resumeAppAudio();
              loadInterstitialAd(); // Preload next
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('[AdService] Interstitial failed to show: $error');
              ad.dispose();
              _interstitialAd = null;
              _resumeAppAudio();
              loadInterstitialAd(); // Preload next
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('[AdService] InterstitialAd failed to load: $error');
          _interstitialAd = null;
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  /// Shows full-screen interstitial ad if available and cooldown has elapsed.
  /// [onComplete] is guaranteed to be called either after ad dismiss OR immediately if ad unavailable/on cooldown.
  void showInterstitialAd({VoidCallback? onComplete, bool ignoreCooldown = false}) {
    if (!isPlatformSupported || !isAdsEnabled.value) {
      onComplete?.call();
      return;
    }

    final now = DateTime.now();
    if (!ignoreCooldown && _lastInterstitialTime != null) {
      final elapsedSeconds = now.difference(_lastInterstitialTime!).inSeconds;
      if (elapsedSeconds < interstitialCooldownSeconds) {
        debugPrint('[AdService] Interstitial throttled (cooldown $elapsedSeconds / $interstitialCooldownSeconds s).');
        onComplete?.call();
        return;
      }
    }

    if (_interstitialAd == null) {
      debugPrint('[AdService] Interstitial not ready yet.');
      loadInterstitialAd(); // Try loading for next time
      onComplete?.call();
      return;
    }

    // Attach one-time listener to handle onComplete callback
    final ad = _interstitialAd!;
    _lastInterstitialTime = now;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        debugPrint('[AdService] Interstitial opened.');
        _pauseAppAudio();
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('[AdService] Interstitial closed by user.');
        ad.dispose();
        _interstitialAd = null;
        _resumeAppAudio();
        onComplete?.call();
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Interstitial failed to display: $error');
        ad.dispose();
        _interstitialAd = null;
        _resumeAppAudio();
        onComplete?.call();
        loadInterstitialAd();
      },
    );

    ad.show();
  }

  void _pauseAppAudio() {
    try {
      if (Get.isRegistered<AudioService>()) {
        AudioService.to.duckBgMusic(true);
      }
    } catch (_) {}
  }

  void _resumeAppAudio() {
    try {
      if (Get.isRegistered<AudioService>()) {
        AudioService.to.duckBgMusic(false);
      }
    } catch (_) {}
  }

  @override
  void onClose() {
    _interstitialAd?.dispose();
    super.onClose();
  }
}
