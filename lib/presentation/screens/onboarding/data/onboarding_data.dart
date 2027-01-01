import 'package:flutter/widgets.dart';
import 'package:tasky/core/constants/app_assets.dart';

abstract final class OnboardingData {
  static const int pageCount = 2;

  /// The illustrations contain text, so Arabic has its own right-to-left set.
  static List<String> imagePathsFor(Locale locale) {
    return locale.languageCode == 'ar'
        ? const [AppAssets.onboarding1Ar, AppAssets.onboarding2Ar]
        : const [AppAssets.onboarding1, AppAssets.onboarding2];
  }
}
