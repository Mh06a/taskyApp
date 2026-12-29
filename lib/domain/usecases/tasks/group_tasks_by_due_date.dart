import 'package:tasky/core/enums/due_group.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';

/// Meant for open items: it looks only at the due day.
final class GroupTasksByDueDate {
  const GroupTasksByDueDate();

  /// Groups one-off tasks. Recurring tasks are skipped: group their
  /// occurrences with [forInstances].
  Map<DueGroup, List<Task>> call(List<Task> tasks, DateTime now) {
    final groups = _emptyGroups<Task>();

    for (final task in tasks) {
      if (task.isDone || task.isRecurring) continue;
      groups[_groupFor(task.dueDate, now.dateOnly)]!.add(task);
    }

    return groups;
  }

  Map<DueGroup, List<TaskInstance>> forInstances(
    List<TaskInstance> instances,
    DateTime now,
  ) {
    final groups = _emptyGroups<TaskInstance>();

    for (final instance in instances) {
      if (instance.isDone) continue;
      groups[_groupFor(instance.date, now.dateOnly)]!.add(instance);
    }

    return groups;
  }

  Map<DueGroup, List<T>> _emptyGroups<T>() => {
    for (final group in DueGroup.values) group: <T>[],
  };

  DueGroup _groupFor(DateTime? due, DateTime today) {
    if (due == null) return DueGroup.noDate;
    final dueDay = due.dateOnly;
    if (dueDay.isBefore(today)) return DueGroup.overdue;
    if (dueDay == today) return DueGroup.today;
    return DueGroup.later;
  }
}
