import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/ad_service.dart';

/// Reusable Kid-Friendly Adaptive Banner Ad Widget.
/// Hides cleanly (`SizedBox.shrink()`) until an ad actually loads so empty shells never appear.
class AdBannerWidget extends StatefulWidget {
  final EdgeInsetsGeometry margin;
  final bool showHeader;

  const AdBannerWidget({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
    this.showHeader = false,
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  AdSize? _adSize;
  bool _isLoaded = false;
  bool _hasStartedLoad = false;
  Timer? _retryTimer;
  int _retryAttempt = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStartedLoad) {
      _hasStartedLoad = true;
      _loadBanner();
    }
  }

  Future<void> _loadBanner() async {
    _retryTimer?.cancel();
    if (!mounted || !Get.isRegistered<AdService>()) return;
    final adService = AdService.to;
    if (!adService.isPlatformSupported || !adService.isAdsEnabled.value) return;

    final unitId = adService.bannerAdUnitId;
    if (unitId.isEmpty) return;

    final width = (MediaQuery.sizeOf(context).width - 40).truncate();
    AdSize? adaptiveSize;
    // Try Anchored Adaptive Banner first; on retry fallback to standard 320x50 for higher fill
    if (_retryAttempt == 0 && width > 120) {
      try {
        adaptiveSize = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
      } catch (_) {}
    }
    final sizeToLoad = adaptiveSize ?? AdSize.banner;
    if (!mounted) return;

    _bannerAd?.dispose();
    _bannerAd = BannerAd(
      adUnitId: unitId,
      size: sizeToLoad,
      request: adService.createAdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          adService.lastBannerDiag.value = 'Loaded ($unitId)';
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _adSize = sizeToLoad;
            _isLoaded = true;
            _retryAttempt = 0;
          });
        },
        onAdFailedToLoad: (ad, error) {
          adService.lastBannerDiag.value =
              'Failed (${error.code}): ${error.message}';
          ad.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });

            _retryAttempt++;
            final delaySec = _retryAttempt == 1 ? 4 : (_retryAttempt == 2 ? 15 : 30);
            _retryTimer?.cancel();
            _retryTimer = Timer(Duration(seconds: delaySec), () {
              if (mounted && (_bannerAd == null || !_isLoaded)) {
                _loadBanner();
              }
            });
          }
        },
      ),
    );

    _bannerAd?.load();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_bannerAd == null || !_isLoaded) {
      return const SizedBox.shrink();
    }

    final adBox = Container(
      width: (_adSize ?? _bannerAd!.size).width.toDouble(),
      height: (_adSize ?? _bannerAd!.size).height.toDouble(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: AdWidget(ad: _bannerAd!),
    );

    if (!widget.showHeader) {
      return Container(
        margin: widget.margin,
        alignment: Alignment.center,
        child: adBox,
      );
    }

    return Container(
      margin: widget.margin,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
        boxShadow: AppColors.clayShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
            decoration: BoxDecoration(
              color: AppColors.pastelLavender,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("🌟", style: TextStyle(fontSize: 10.0)),
                SizedBox(width: 4.0),
                Text(
                  "Learning Partner • Kid Safe Ad",
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10.0,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6.0),
          Center(child: adBox),
        ],
      ),
    );
  }
}
