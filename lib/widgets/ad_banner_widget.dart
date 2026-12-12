import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_service.dart';

class AdBannerWidget extends StatefulWidget {
  final AdSize adSize;
  final EdgeInsetsGeometry? margin;
  final bool useSafeArea;

  const AdBannerWidget({
    super.key,
    this.adSize = AdSize.banner,
    this.margin,
    this.useSafeArea = true,
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    AdService.instance.adsReadyNotifier.addListener(_onAdsReadyChanged);
    _loadBanner();
  }

  void _onAdsReadyChanged() {
    if (!mounted) return;
    if (AdService.instance.adsReadyNotifier.value) {
      _loadBanner();
    }
  }

  void _loadBanner() {
    if (!AdService.instance.canRequestAds ||
        !AdService.instance.isInitialized ||
        _bannerAd != null) {
      return;
    }

    _bannerAd = BannerAd(
      adUnitId: AdService.instance.bannerAdUnitId,
      size: widget.adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('[AdBannerWidget] Banner loaded successfully.');
          if (mounted) {
            setState(() {
              _isLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('[AdBannerWidget] Banner failed to load: ${error.message} (code: ${error.code})');
          ad.dispose();
          _bannerAd = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    AdService.instance.adsReadyNotifier.removeListener(_onAdsReadyChanged);
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdService.instance.canRequestAds || !_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    final content = Container(
      margin: widget.margin,
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );

    if (!widget.useSafeArea) return content;

    return SafeArea(
      top: false,
      child: content,
    );
  }
}

