import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/formatters/recurrence_formatter.dart';
import 'package:tasky/presentation/formatters/task_date_formatter.dart';

/// Builds the supporting line of a task row: "Today · 5:00 PM · Repeats weekly".
abstract final class TaskMetaFormatter {
  static String format(
    TaskInstance instance, {
    required String locale,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final date = instance.date;
    final parts = <String>[
      if (date == null)
        l10n.noDueDate
      else
        TaskDateFormatter.formatDueDateTime(
          date,
          hasDueTime: instance.task.hasDueTime,
          locale: locale,
          now: now,
          l10n: l10n,
        ),
      if (instance.isOverdue(now)) l10n.overdue,
      if (instance.task.recurrenceRule case final rule?)
        RecurrenceFormatter.repeatsLabel(rule, l10n),
    ];

    return parts.join(TaskDateFormatter.separator);
  }
}
