import 'package:intl/intl.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Turns a [RecurrenceRule] into short, readable localized phrases.
abstract final class RecurrenceFormatter {
  /// "Repeats weekly": the compact label shown on task cards.
  static String repeatsLabel(RecurrenceRule rule, AppLocalizations l10n) {
    final n = rule.interval;

    return switch (rule.frequency) {
      RecurrenceFrequency.daily when n == 1 => l10n.repeatsDaily,
      RecurrenceFrequency.custom when n == 1 => l10n.repeatsDaily,
      RecurrenceFrequency.daily ||
      RecurrenceFrequency.custom => l10n.everyDays(n),
      RecurrenceFrequency.weekly when n == 1 => l10n.repeatsWeekly,
      RecurrenceFrequency.weekly => l10n.everyWeeks(n),
      RecurrenceFrequency.monthly when n == 1 => l10n.repeatsMonthly,
      RecurrenceFrequency.monthly => l10n.everyMonths(n),
    };
  }

  /// "Every Wednesday", "Every 2 weeks on Mon, Wed", "Every month on the 18th".
  /// [dueDate] supplies the weekday or day of month the rule falls back to.
  static String summary(
    RecurrenceRule rule, {
    required DateTime dueDate,
    required AppLocalizations l10n,
    required String locale,
  }) {
    final n = rule.interval;

    switch (rule.frequency) {
      case RecurrenceFrequency.daily:
      case RecurrenceFrequency.custom:
        return n == 1 ? l10n.everyDay : l10n.everyDays(n);

      case RecurrenceFrequency.weekly:
        final days = _selectedWeekdays(rule, dueDate);
        final separator = locale.startsWith('ar') ? '، ' : ', ';
        if (n == 1) {
          final names = days
              .map((d) => DateFormat.EEEE(locale).format(DateTime(2024, 1, d)))
              .join(separator);
          return l10n.everyWeekday(names);
        }
        final names = days
            .map((d) => DateFormat.E(locale).format(DateTime(2024, 1, d)))
            .join(separator);
        return l10n.everyWeeksOn(n, names);

      case RecurrenceFrequency.monthly:
        return l10n.everyMonthOn(n, dueDate.day);
    }
  }

  /// Weekdays (1 = Monday) a weekly rule fires on, sorted.
  static List<int> _selectedWeekdays(RecurrenceRule rule, DateTime dueDate) {
    final days = rule.daysOfWeek;
    if (days == null || days.isEmpty) return [dueDate.weekday];

    return [...days]..sort();
  }
}
