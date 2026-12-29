import 'package:flutter/widgets.dart';

extension TextSpacing on BuildContext {
  /// Letter spacing for Latin headings. Always zero in Arabic, where any
  /// spacing breaks the joined letters apart.
  double tracking(double value) =>
      Localizations.localeOf(this).languageCode == 'ar' ? 0 : value;
}
