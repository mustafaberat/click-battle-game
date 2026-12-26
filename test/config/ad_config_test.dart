import 'package:clickbattle/configs/ad_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  test(
    'Families policy: G rating, child-directed, under-age, non-personalized',
    () {
      final config = ClickBattleAdConfig.familiesRequestConfiguration;
      expect(config.maxAdContentRating, MaxAdContentRating.g);
      // ignore: deprecated_member_use
      expect(
        config.tagForChildDirectedTreatment,
        TagForChildDirectedTreatment.yes,
      );
      // ignore: deprecated_member_use
      expect(config.tagForUnderAgeOfConsent, TagForUnderAgeOfConsent.yes);
      expect(config.ageRestrictedTreatment, AgeRestrictedTreatment.child);
      expect(ClickBattleAdConfig.request.nonPersonalizedAds, isTrue);
    },
  );
}
