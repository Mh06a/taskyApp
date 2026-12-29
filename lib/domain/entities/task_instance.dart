import 'package:equatable/equatable.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';

/// One thing the user can see and tick off.
///
/// A one-off task is a single instance. A recurring task expands into one
/// instance per occurrence date, each with its own completion state.
class TaskInstance extends Equatable {
  const TaskInstance({required this.task, this.date, this.occurrence});

  final Task task;

  /// Due date (and time, if the task has one) of this instance.
  /// Null only for a one-off task without a due date.
  final DateTime? date;

  /// The stored completion record. Null for one-off tasks and for occurrences
  /// that were never touched.
  final TaskOccurrence? occurrence;

  bool get isRecurring => task.isRecurring;

  DateTime? get completedAt =>
      isRecurring ? occurrence?.completedAt : task.completedAt;

  bool get isDone => completedAt != null;

  /// Stable identity for lists: the task id, plus the day for occurrences.
  String get key {
    final day = date;
    if (!isRecurring || day == null) return task.id;
    final month = day.month.toString().padLeft(2, '0');
    final dayOfMonth = day.day.toString().padLeft(2, '0');
    return '${task.id}@${day.year}-$month-$dayOfMonth';
  }

  bool isOverdue(DateTime now) {
    final due = date;
    if (isDone || due == null) return false;
    if (task.hasDueTime) return due.isBefore(now);
    return due.dateOnly.isBefore(now.dateOnly);
  }

  bool isDueToday(DateTime now) {
    final due = date;
    if (due == null) return false;
    return due.dateOnly == now.dateOnly;
  }

  @override
  List<Object?> get props => [task, date, occurrence];
}
