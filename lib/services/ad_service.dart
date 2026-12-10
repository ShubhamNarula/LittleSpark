import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'audio_service.dart';

/// Central Ad Service managing Google Mobile Ads (Banner, Smart Interstitial, and Rewarded Video).
/// Configured for child-directed compliance (COPPA, GDPR-K, Google Play Families Policy).
class AdService extends GetxService {
  static AdService get to => Get.find<AdService>();

  // ── Production AdMob Unit IDs ──────────────────────────────────
  static const String prodAppIdAndroid = 'ca-app-pub-2636475604438566~7497868484';
  static const String prodAppIdIOS = 'ca-app-pub-2636475604438566~7497868484';

  static const String prodBannerIdAndroid = 'ca-app-pub-2636475604438566/5038246162';
  static const String prodBannerIdIOS = 'ca-app-pub-2636475604438566/5038246162';

  static const String prodInterstitialIdAndroid = 'ca-app-pub-2636475604438566/7664409508';
  static const String prodInterstitialIdIOS = 'ca-app-pub-2636475604438566/7664409508';

  /// Paste your AdMob Rewarded Video Ad Unit ID here once created in AdMob Console.
  /// Leaving empty keeps Rewarded Ad buttons safely hidden in release builds (Play Policy compliant),
  /// while using Google's official Test Rewarded Ad ID automatically in debug builds.
  static const String prodRewardedIdAndroid = '';
  static const String prodRewardedIdIOS = '';

  // ── Official Google Test Ad Unit IDs ───────────────────────────
  static const String testBannerIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String testBannerIdIOS = 'ca-app-pub-3940256099942544/2934735716';
  static const String testInterstitialIdAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String testInterstitialIdIOS = 'ca-app-pub-3940256099942544/4411468910';
  static const String testRewardedIdAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const String testRewardedIdIOS = 'ca-app-pub-3940256099942544/1712485313';

  final RxBool forceProductionAds = false.obs;
  final RxBool forceTestAds = false.obs;
  final RxBool isAdsEnabled = true.obs;

  // ── Interstitial State & Smart Pacing ─────────────────────────
  InterstitialAd? _interstitialAd;
  bool _isInterstitialLoading = false;
  DateTime? _lastInterstitialTime;
  DateTime? _activityStartTime;

  /// Live AdMob diagnostics (visible only inside math-gated Parent Insights)
  final RxString lastBannerDiag = 'Initializing...'.obs;
  final RxString lastInterstitialDiag = 'Loading...'.obs;

  /// 45s minimum gap between interstitials so children never feel spammed
  final int interstitialCooldownSeconds = 45;

  // ── Rewarded Ad State ─────────────────────────────────────────
  RewardedAd? _rewardedAd;
  bool _isRewardedLoading = false;
  final RxBool isRewardedReady = false.obs;

  bool get isPlatformSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  String get testBannerId => Platform.isAndroid ? testBannerIdAndroid : testBannerIdIOS;
  String get testInterstitialId => Platform.isAndroid ? testInterstitialIdAndroid : testInterstitialIdIOS;
  String get testRewardedId => Platform.isAndroid ? testRewardedIdAndroid : testRewardedIdIOS;

  String get bannerAdUnitId {
    if (!isPlatformSupported) return '';
    if (forceTestAds.value) return testBannerId;
    if (kReleaseMode || forceProductionAds.value) {
      return Platform.isAndroid ? prodBannerIdAndroid : prodBannerIdIOS;
    }
    return testBannerId;
  }

  String get interstitialAdUnitId {
    if (!isPlatformSupported) return '';
    if (forceTestAds.value) return testInterstitialId;
    if (kReleaseMode || forceProductionAds.value) {
      return Platform.isAndroid ? prodInterstitialIdAndroid : prodInterstitialIdIOS;
    }
    return testInterstitialId;
  }

  String get rewardedAdUnitId {
    if (!isPlatformSupported) return '';
    if (forceTestAds.value) return testRewardedId;
    if (kReleaseMode || forceProductionAds.value) {
      return Platform.isAndroid ? prodRewardedIdAndroid : prodRewardedIdIOS;
    }
    return testRewardedId;
  }

  bool get isRewardedConfigured => rewardedAdUnitId.isNotEmpty;

  /// Mark the beginning of a game or lesson so quick back-outs (<20s) never show ads
  void beginActivity() {
    _activityStartTime = DateTime.now();
  }

  /// Builds a child-safe non-personalized AdRequest with extended timeout.
  AdRequest createAdRequest() => const AdRequest(
        nonPersonalizedAds: true,
        httpTimeoutMillis: 15000,
      );

  /// Initialize Mobile Ads SDK with Play Store Families Policy & COPPA flags
  Future<AdService> init() async {
    if (!isPlatformSupported) {
      debugPrint('[AdService] Platform not supported for Google Mobile Ads. Skipping.');
      return this;
    }

    try {
      final RequestConfiguration requestConfiguration = RequestConfiguration(
        ageRestrictedTreatment: AgeRestrictedTreatment.child,
        maxAdContentRating: MaxAdContentRating.g,
      );
      await MobileAds.instance.updateRequestConfiguration(requestConfiguration);

      final status = await MobileAds.instance.initialize();
      debugPrint('[AdService] MobileAds initialized: ${status.adapterStatuses}');

      loadInterstitialAd();
      if (isRewardedConfigured) {
        loadRewardedAd();
      }
    } catch (e) {
      debugPrint('[AdService] Error during initialization: $e');
      lastInterstitialDiag.value = 'Init error: $e';
    }

    return this;
  }

  // ── Interstitial Ad Logic ─────────────────────────────────────

  void loadInterstitialAd() {
    if (!isPlatformSupported || !isAdsEnabled.value || _isInterstitialLoading) return;
    if (_interstitialAd != null) return;

    _isInterstitialLoading = true;
    final adUnitId = interstitialAdUnitId;
    if (adUnitId.isEmpty) {
      _isInterstitialLoading = false;
      return;
    }

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: createAdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
          lastInterstitialDiag.value = 'Ready ($adUnitId)';
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('[AdService] Interstitial failed ($adUnitId): ${error.code} ${error.message}');
          _interstitialAd = null;
          _isInterstitialLoading = false;
          lastInterstitialDiag.value = 'Failed (${error.code}): ${error.message}';

          Future.delayed(const Duration(seconds: 30), () {
            if (_interstitialAd == null && !_isInterstitialLoading) {
              loadInterstitialAd();
            }
          });
        },
      ),
    );
  }

  /// Smart Interstitial: shows ONLY if child played >= [minSecondsPlayed] AND cooldown elapsed.
  /// Prevents annoying kids who open a screen and immediately tap Back.
  void showSmartInterstitial({
    VoidCallback? onComplete,
    int minSecondsPlayed = 22,
    bool forceOnCompletion = false,
  }) {
    if (_activityStartTime != null && !forceOnCompletion) {
      final playedSecs = DateTime.now().difference(_activityStartTime!).inSeconds;
      if (playedSecs < minSecondsPlayed) {
        onComplete?.call();
        return;
      }
    }

    showInterstitialAd(onComplete: onComplete);
  }

  void showInterstitialAd({VoidCallback? onComplete, bool ignoreCooldown = false}) {
    if (!isPlatformSupported || !isAdsEnabled.value) {
      onComplete?.call();
      return;
    }

    final now = DateTime.now();
    if (!ignoreCooldown && _lastInterstitialTime != null) {
      final elapsedSeconds = now.difference(_lastInterstitialTime!).inSeconds;
      if (elapsedSeconds < interstitialCooldownSeconds) {
        onComplete?.call();
        return;
      }
    }

    if (_interstitialAd == null) {
      loadInterstitialAd();
      onComplete?.call();
      return;
    }

    final ad = _interstitialAd!;
    _lastInterstitialTime = now;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => _pauseAppAudio(),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _resumeAppAudio();
        onComplete?.call();
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        _resumeAppAudio();
        onComplete?.call();
        loadInterstitialAd();
      },
    );

    ad.show();
  }

  // ── Rewarded Video Ad Logic (Highest eCPM + Optional) ────────

  void loadRewardedAd() {
    if (!isPlatformSupported || !isAdsEnabled.value || _isRewardedLoading) return;
    if (_rewardedAd != null || !isRewardedConfigured) return;

    _isRewardedLoading = true;
    final adUnitId = rewardedAdUnitId;

    RewardedAd.load(
      adUnitId: adUnitId,
      request: createAdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
          isRewardedReady.value = true;
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('[AdService] RewardedAd failed ($adUnitId): ${error.code} ${error.message}');
          _rewardedAd = null;
          _isRewardedLoading = false;
          isRewardedReady.value = false;

          Future.delayed(const Duration(seconds: 60), () {
            if (_rewardedAd == null && !_isRewardedLoading) {
              loadRewardedAd();
            }
          });
        },
      ),
    );
  }

  /// Shows optional Rewarded Video Ad and invokes [onUserEarnedReward] only if watched.
  void showRewardedAd({
    required VoidCallback onUserEarnedReward,
    VoidCallback? onNotAvailable,
  }) {
    if (!isPlatformSupported || !isAdsEnabled.value || _rewardedAd == null) {
      onNotAvailable?.call();
      if (isRewardedConfigured) loadRewardedAd();
      return;
    }

    final ad = _rewardedAd!;
    _rewardedAd = null;
    isRewardedReady.value = false;
    bool rewarded = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _pauseAppAudio(),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _resumeAppAudio();
        loadRewardedAd();
        if (rewarded) {
          onUserEarnedReward();
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _resumeAppAudio();
        loadRewardedAd();
        onNotAvailable?.call();
      },
    );

    ad.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        rewarded = true;
      },
    );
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
    _rewardedAd?.dispose();
    super.onClose();
  }
}
