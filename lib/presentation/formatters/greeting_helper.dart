import 'package:tasky/l10n/app_localizations.dart';

abstract final class GreetingHelper {
  static const int _morningStartHour = 5;
  static const int _afternoonStartHour = 12;
  static const int _eveningStartHour = 17;

  static String getGreeting(DateTime now, AppLocalizations l10n) {
    final hour = now.hour;

    if (hour >= _eveningStartHour) return l10n.goodEvening;

    if (hour >= _afternoonStartHour) return l10n.goodAfternoon;

    if (hour >= _morningStartHour) return l10n.goodMorning;

    return l10n.hello;
  }
}
