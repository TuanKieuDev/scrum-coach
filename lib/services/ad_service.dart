import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // =========================================================================
  // MASTER SWITCH (CỜ BẬT / TẮT QUẢNG CÁO TOÀN BỘ ỨNG DỤNG)
  // =========================================================================
  /// - `true` : BẬT toàn bộ quảng cáo (Banner, Interstitial, Native, Rewarded)
  /// - `false`: TẮT sạch toàn bộ quảng cáo (Dành cho gói VIP, Demo hoặc khi muốn tắt)
  static bool enableAds = false;

  /// Hàm hỗ trợ bật / tắt quảng cáo linh hoạt trong lúc chạy app (runtime)
  static void setAdsEnabled(bool enabled) {
    enableAds = enabled;
    if (!enabled) {
      instance._canRequestAds = false;
      instance._isPrivacyOptionsRequired = false;
      instance.adsReadyNotifier.value = false;
      instance.privacyOptionsRequiredNotifier.value = false;
    }
  }

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool _canRequestAds = false;
  bool _isPrivacyOptionsRequired = false;

  final ValueNotifier<bool> adsReadyNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> privacyOptionsRequiredNotifier = ValueNotifier<bool>(false);

  /// Check if ads are enabled and current platform supports Google Mobile Ads
  bool get isSupported => enableAds && !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Check if ads are supported and user consent allows requesting ads
  bool get canRequestAds => isSupported && _canRequestAds;

  /// Whether a privacy options entry point (GDPR/EEA/UK) is required
  bool get isPrivacyOptionsRequired => isSupported && _isPrivacyOptionsRequired;

  // ==========================================
  // AD UNIT IDS (Test IDs vs Production IDs)
  // ==========================================

  /// Banner Ad Unit ID
  String get bannerAdUnitId {
    if (!isSupported) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111' // Android Test Banner
          : 'ca-app-pub-3940256099942544/2934735716'; // iOS Test Banner
    }
    // TODO: Thay thế bằng Ad Unit ID thật từ tài khoản AdMob của bạn khi xuất bản
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/6300978111'
        : 'ca-app-pub-3940256099942544/2934735716';
  }

  /// Interstitial Ad Unit ID (Quảng cáo toàn màn hình)
  String get interstitialAdUnitId {
    if (!isSupported) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712' // Android Test Interstitial
          : 'ca-app-pub-3940256099942544/4411468910'; // iOS Test Interstitial
    }
    // TODO: Thay thế bằng Ad Unit ID thật từ tài khoản AdMob của bạn khi xuất bản
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/1033173712'
        : 'ca-app-pub-3940256099942544/4411468910';
  }

  /// Rewarded Ad Unit ID (Quảng cáo thưởng)
  String get rewardedAdUnitId {
    if (!isSupported) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/5224354917' // Android Test Rewarded
          : 'ca-app-pub-3940256099942544/1712485313'; // iOS Test Rewarded
    }
    // TODO: Thay thế bằng Ad Unit ID thật từ tài khoản AdMob của bạn khi xuất bản
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/5224354917'
        : 'ca-app-pub-3940256099942544/1712485313';
  }

  /// Native Ad Unit ID (Quảng cáo gốc tự nhiên)
  String get nativeAdUnitId {
    if (!isSupported) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/2247696110' // Android Test Native
          : 'ca-app-pub-3940256099942544/3986624511'; // iOS Test Native
    }
    // TODO: Thay thế bằng Ad Unit ID thật từ tài khoản AdMob của bạn khi xuất bản
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/2247696110'
        : 'ca-app-pub-3940256099942544/3986624511';
  }

  // ==========================================
  // INITIALIZATION & UMP CONSENT (GDPR)
  // ==========================================

  Future<void> initialize() async {
    if (!isSupported) return;
    await _gatherConsent();
  }

  Future<void> _gatherConsent() async {
    final completer = Completer<void>();

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
            if (formError != null) {
              debugPrint('[AdService] UMP form error: ${formError.message}');
            }
          });
          await _refreshConsentState();
        } catch (e) {
          debugPrint('[AdService] Failed during UMP consent flow: $e');
        } finally {
          if (!completer.isCompleted) {
            completer.complete();
          }
        }
      },
      (error) async {
        debugPrint('[AdService] Consent info update failed: ${error.message}');
        try {
          await _refreshConsentState();
        } catch (e) {
          debugPrint('[AdService] Failed to refresh cached consent state: $e');
        } finally {
          if (!completer.isCompleted) {
            completer.complete();
          }
        }
      },
    );

    await completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () async {
        debugPrint('[AdService] UMP consent check timed out; checking cached status.');
        await _refreshConsentState();
      },
    );
  }

  Future<void> _refreshConsentState() async {
    try {
      final canRequest = await ConsentInformation.instance.canRequestAds();
      final privacyStatus =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();

      _canRequestAds = canRequest;
      _isPrivacyOptionsRequired =
          privacyStatus == PrivacyOptionsRequirementStatus.required;
      privacyOptionsRequiredNotifier.value = isPrivacyOptionsRequired;

      if (canRequest) {
        await _initializeMobileAds();
      }
    } catch (e) {
      debugPrint('[AdService] Error refreshing UMP consent state: $e');
    }
  }

  Future<void> _initializeMobileAds() async {
    if (!isSupported || _isInitialized || !_canRequestAds) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      adsReadyNotifier.value = true;
      debugPrint('[AdService] Google Mobile Ads initialized successfully.');

      // Tải trước một quảng cáo toàn màn hình sẵn sàng hiển thị khi cần
      loadInterstitialAd();
    } catch (e) {
      debugPrint('[AdService] Failed to initialize MobileAds: $e');
    }
  }

  /// Presents Google UMP privacy options form so users in EEA/UK can update consent
  Future<FormError?> showPrivacyOptionsForm() async {
    if (!isSupported) return null;

    final completer = Completer<FormError?>();
    await ConsentForm.showPrivacyOptionsForm((formError) async {
      await _refreshConsentState();
      if (!completer.isCompleted) {
        completer.complete(formError);
      }
    });
    return completer.future;
  }

  // ==========================================
  // INTERSTITIAL AD (Quảng cáo xen kẽ)
  // ==========================================

  InterstitialAd? _interstitialAd;
  bool _isInterstitialLoading = false;

  void loadInterstitialAd() {
    if (!canRequestAds || _isInterstitialLoading || _interstitialAd != null) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
          debugPrint('[AdService] InterstitialAd loaded successfully.');
        },
        onAdFailedToLoad: (error) {
          debugPrint('[AdService] InterstitialAd failed to load: ${error.message}');
          _interstitialAd = null;
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  /// Hiển thị Interstitial Ad (ví dụ khi nộp bài thi)
  /// [onDismissed]: Callback được gọi sau khi đóng quảng cáo hoặc nếu quảng cáo không khả dụng
  void showInterstitialAd({required VoidCallback onDismissed}) {
    if (!canRequestAds || _interstitialAd == null) {
      onDismissed();
      if (canRequestAds) {
        loadInterstitialAd();
      }
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        loadInterstitialAd(); // Chuẩn bị sẵn cho lần tiếp theo
        onDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Failed to show InterstitialAd: ${error.message}');
        ad.dispose();
        _interstitialAd = null;
        loadInterstitialAd();
        onDismissed();
      },
    );

    _interstitialAd!.show();
  }

  // ==========================================
  // REWARDED AD (Quảng cáo có thưởng)
  // ==========================================

  RewardedAd? _rewardedAd;
  bool _isRewardedLoading = false;

  void loadRewardedAd() {
    if (!canRequestAds || _isRewardedLoading || _rewardedAd != null) return;
    _isRewardedLoading = true;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
          debugPrint('[AdService] RewardedAd loaded successfully.');
        },
        onAdFailedToLoad: (error) {
          debugPrint('[AdService] RewardedAd failed to load: ${error.message}');
          _rewardedAd = null;
          _isRewardedLoading = false;
        },
      ),
    );
  }

  /// Hiển thị Rewarded Ad (ví dụ mở khóa lời giải hoặc mở khóa đề thi)
  void showRewardedAd({
    required void Function(RewardItem reward) onUserEarnedReward,
    VoidCallback? onDismissed,
  }) {
    if (!canRequestAds || _rewardedAd == null) {
      onDismissed?.call();
      if (canRequestAds) {
        loadRewardedAd();
      }
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Failed to show RewardedAd: ${error.message}');
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
        onDismissed?.call();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (_, reward) {
        onUserEarnedReward(reward);
      },
    );
  }
}

