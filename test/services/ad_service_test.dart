import 'package:flutter_test/flutter_test.dart';
import 'package:scrum_exam_prep/services/ad_service.dart';

void main() {
  group('AdService master switch tests', () {
    late bool previousEnableAds;

    setUp(() {
      previousEnableAds = AdService.enableAds;
    });

    tearDown(() {
      AdService.setAdsEnabled(previousEnableAds);
    });

    test('disabling enableAds disables isSupported and immediately invokes callbacks', () {
      AdService.setAdsEnabled(false);
      expect(AdService.enableAds, isFalse);
      expect(AdService.instance.isSupported, isFalse);
      expect(AdService.instance.canRequestAds, isFalse);
      expect(AdService.instance.isPrivacyOptionsRequired, isFalse);
      expect(AdService.instance.adsReadyNotifier.value, isFalse);
      expect(AdService.instance.bannerAdUnitId, isEmpty);
      expect(AdService.instance.interstitialAdUnitId, isEmpty);
      expect(AdService.instance.nativeAdUnitId, isEmpty);

      bool interstitialDismissed = false;
      AdService.instance.showInterstitialAd(
        onDismissed: () => interstitialDismissed = true,
      );
      expect(interstitialDismissed, isTrue);

      bool rewardedDismissed = false;
      AdService.instance.showRewardedAd(
        onUserEarnedReward: (_) {},
        onDismissed: () => rewardedDismissed = true,
      );
      expect(rewardedDismissed, isTrue);
    });
  });
}
