import 'package:intl/intl.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/l10n/app_localizations.dart';

abstract final class TaskDateFormatter {
  static const String separator = ' · ';

  /// "WEDNESDAY, 18 NOVEMBER" style heading (callers upper-case it if needed).
  static String formatHeaderDate(DateTime date, {required String locale}) {
    return DateFormat('EEEE, d MMMM', locale).format(date);
  }

  /// "Wed, 18 Nov 2026".
  static String formatFullDate(DateTime date, {required String locale}) {
    return DateFormat('EEE, d MMM y', locale).format(date);
  }

  static String formatDueDate(
    DateTime date, {
    required String locale,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final today = now.dateOnly;
    final dueDate = date.dateOnly;

    if (dueDate == today) return l10n.today;

    if (dueDate == today.addCalendarDays(1)) return l10n.tomorrow;

    if (dueDate == today.addCalendarDays(-1)) return l10n.yesterday;

    return DateFormat('MMM d', locale).format(date);
  }

  static String formatDueTime(DateTime date, {required String locale}) {
    return DateFormat('h:mm a', locale).format(date);
  }

  static String formatDueDateTime(
    DateTime date, {
    required bool hasDueTime,
    required String locale,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final dateLabel = formatDueDate(date, locale: locale, now: now, l10n: l10n);

    if (!hasDueTime) return dateLabel;

    return '$dateLabel$separator${formatDueTime(date, locale: locale)}';
  }
}
