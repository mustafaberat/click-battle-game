import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Play Families / Everyone: ads must match the store content rating.
/// Apply [familiesRequestConfiguration] before and after SDK init.
abstract final class ClickBattleAdConfig {
  static RequestConfiguration get familiesRequestConfiguration {
    return RequestConfiguration(
      maxAdContentRating: MaxAdContentRating.g,
      // ignore: deprecated_member_use
      tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes,
      // ignore: deprecated_member_use
      tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.yes,
      ageRestrictedTreatment: AgeRestrictedTreatment.child,
    );
  }

  static const AdRequest request = AdRequest(nonPersonalizedAds: true);
}
