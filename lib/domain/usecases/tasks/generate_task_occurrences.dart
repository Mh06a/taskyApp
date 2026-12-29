import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/domain/entities/task.dart';

final class GenerateTaskOccurrences {
  const GenerateTaskOccurrences();

  /// Generates occurrence dates for [task] between [startDate] and [endDate].
  ///
  /// Guarantees deterministic ordering, preserves original due-time (if [task.hasDueTime] is true),
  /// and preserves target day-of-month across variable month lengths (e.g. Jan 31 -> Feb 28 -> Mar 31).
  ///
  /// `custom` repeats every `interval` days, like `daily`. Days are stepped on
  /// the calendar, so daylight-saving changes never shift a date.
  List<DateTime> call({
    required Task task,
    required DateTime startDate,
    required DateTime endDate,
    int? maxLimit = 30,
  }) {
    final rule = task.recurrenceRule;
    final baseDueDate = task.dueDate;
    if (rule == null || baseDueDate == null || maxLimit == 0) return const [];
    if (startDate.isAfter(endDate)) return const [];

    final occurrences = <DateTime>[];
    final startDay = startDate.dateOnly;
    final endDay = endDate.dateOnly;
    final ruleEndDay = rule.endDate?.dateOnly;

    final targetDayOfMonth = baseDueDate.day;
    final interval = rule.interval > 0 ? rule.interval : 1;

    switch (rule.frequency) {
      case RecurrenceFrequency.daily:
      case RecurrenceFrequency.custom:
        _generateDailyOrCustom(
          task: task,
          baseDueDate: baseDueDate,
          interval: interval,
          startDay: startDay,
          endDay: endDay,
          ruleEndDay: ruleEndDay,
          ruleCount: rule.occurrenceCount,
          maxLimit: maxLimit,
          occurrences: occurrences,
        );
        break;

      case RecurrenceFrequency.weekly:
        _generateWeekly(
          task: task,
          baseDueDate: baseDueDate,
          interval: interval,
          daysOfWeek: rule.daysOfWeek,
          startDay: startDay,
          endDay: endDay,
          ruleEndDay: ruleEndDay,
          ruleCount: rule.occurrenceCount,
          maxLimit: maxLimit,
          occurrences: occurrences,
        );
        break;

      case RecurrenceFrequency.monthly:
        _generateMonthly(
          task: task,
          baseDueDate: baseDueDate,
          targetDayOfMonth: targetDayOfMonth,
          interval: interval,
          startDay: startDay,
          endDay: endDay,
          ruleEndDay: ruleEndDay,
          ruleCount: rule.occurrenceCount,
          maxLimit: maxLimit,
          occurrences: occurrences,
        );
        break;
    }

    return occurrences;
  }

  void _generateDailyOrCustom({
    required Task task,
    required DateTime baseDueDate,
    required int interval,
    required DateTime startDay,
    required DateTime endDay,
    required DateTime? ruleEndDay,
    required int? ruleCount,
    required int? maxLimit,
    required List<DateTime> occurrences,
  }) {
    final baseDay = baseDueDate.dateOnly;
    final firstRelevantDay = startDay.isAfter(baseDay) ? startDay : baseDay;
    final elapsedCalendarDays = DateTime.utc(
      firstRelevantDay.year,
      firstRelevantDay.month,
      firstRelevantDay.day,
    ).difference(DateTime.utc(baseDay.year, baseDay.month, baseDay.day)).inDays;
    int index = elapsedCalendarDays > 0 ? elapsedCalendarDays ~/ interval : 0;
    DateTime currentDay = baseDay.addCalendarDays(index * interval);
    if (currentDay.isBefore(firstRelevantDay)) {
      index++;
      currentDay = baseDay.addCalendarDays(index * interval);
    }

    while (currentDay.isBefore(endDay) || currentDay == endDay) {
      if (ruleEndDay != null && currentDay.isAfter(ruleEndDay)) break;
      if (ruleCount != null && index >= ruleCount) break;
      if (maxLimit != null && occurrences.length >= maxLimit) break;

      if (currentDay.isAfter(startDay) || currentDay == startDay) {
        occurrences.add(_applyTime(baseDueDate, currentDay, task.hasDueTime));
      }

      index++;
      currentDay = currentDay.addCalendarDays(interval);
    }
  }

  void _generateWeekly({
    required Task task,
    required DateTime baseDueDate,
    required int interval,
    required List<int>? daysOfWeek,
    required DateTime startDay,
    required DateTime endDay,
    required DateTime? ruleEndDay,
    required int? ruleCount,
    required int? maxLimit,
    required List<DateTime> occurrences,
  }) {
    final validDays = daysOfWeek != null && daysOfWeek.isNotEmpty
        ? daysOfWeek
        : [baseDueDate.weekday];

    final baseDayOnly = baseDueDate.dateOnly;
    final baseMonday = baseDayOnly.addCalendarDays(-(baseDayOnly.weekday - 1));

    int weekCycle = 0;
    int totalCount = 0;

    while (true) {
      final currentMonday = baseMonday.addCalendarDays(
        weekCycle * 7 * interval,
      );

      for (int dayOfWeek = 1; dayOfWeek <= 7; dayOfWeek++) {
        if (!validDays.contains(dayOfWeek)) continue;

        final candidate = currentMonday.addCalendarDays(dayOfWeek - 1);

        if (candidate.isBefore(baseDayOnly)) continue;
        if (candidate.isAfter(endDay)) return;
        if (ruleEndDay != null && candidate.isAfter(ruleEndDay)) return;
        if (ruleCount != null && totalCount >= ruleCount) return;
        if (maxLimit != null && occurrences.length >= maxLimit) return;

        if (candidate.isAfter(startDay) || candidate == startDay) {
          occurrences.add(_applyTime(baseDueDate, candidate, task.hasDueTime));
        }

        totalCount++;
      }

      weekCycle++;
    }
  }

  void _generateMonthly({
    required Task task,
    required DateTime baseDueDate,
    required int targetDayOfMonth,
    required int interval,
    required DateTime startDay,
    required DateTime endDay,
    required DateTime? ruleEndDay,
    required int? ruleCount,
    required int? maxLimit,
    required List<DateTime> occurrences,
  }) {
    int monthIndex = 0;

    while (true) {
      final totalMonths =
          (baseDueDate.year * 12 + (baseDueDate.month - 1)) +
          (monthIndex * interval);
      final year = totalMonths ~/ 12;
      final month = (totalMonths % 12) + 1;

      final daysInMonth = DateTime(year, month + 1, 0).day;
      final day = targetDayOfMonth <= daysInMonth
          ? targetDayOfMonth
          : daysInMonth;
      final candidateDay = DateTime(year, month, day);

      if (candidateDay.isAfter(endDay)) break;
      if (ruleEndDay != null && candidateDay.isAfter(ruleEndDay)) break;
      if (ruleCount != null && monthIndex >= ruleCount) break;
      if (maxLimit != null && occurrences.length >= maxLimit) break;

      if (candidateDay.isAfter(startDay) || candidateDay == startDay) {
        occurrences.add(_applyTime(baseDueDate, candidateDay, task.hasDueTime));
      }

      monthIndex++;
    }
  }

  DateTime _applyTime(DateTime base, DateTime dayOnly, bool hasDueTime) {
    if (!hasDueTime) return dayOnly;
    return DateTime(
      dayOnly.year,
      dayOnly.month,
      dayOnly.day,
      base.hour,
      base.minute,
      base.second,
      base.millisecond,
    );
  }
}
