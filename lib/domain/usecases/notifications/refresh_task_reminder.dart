import 'dart:developer' as developer;

import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/tasks/generate_task_occurrences.dart';

/// Keeps the one pending reminder of a task in step with the task.
///
/// A one-off task reminds at its due time. A recurring task reminds at its next
/// occurrence that has not been completed. Reminders are best effort: this
/// never throws and never fails the operation that called it.
final class RefreshTaskReminder {
  const RefreshTaskReminder({
    required TasksRepository tasksRepository,
    required NotificationRepository notificationRepository,
    required Clock clock,
    GenerateTaskOccurrences generator = const GenerateTaskOccurrences(),
  }) : _tasks = tasksRepository,
       _notifications = notificationRepository,
       _clock = clock,
       _generator = generator;

  static const int _horizonDays = 400;

  final TasksRepository _tasks;
  final NotificationRepository _notifications;
  final Clock _clock;
  final GenerateTaskOccurrences _generator;

  Future<void> call(Task task) async {
    try {
      final at = await nextReminderTime(task);
      final result = at == null
          ? await _notifications.cancelReminder(task.id)
          : await _notifications.scheduleReminder(task, at);
      if (result.isErr) {
        developer.log(
          at == null
              ? 'Could not cancel reminder for task ${task.id}.'
              : 'Could not schedule reminder for task ${task.id} at $at.',
          name: 'tasky.notifications',
          error: result.failureOrNull,
        );
      } else {
        developer.log(
          at == null
              ? 'Reminder cancelled for task ${task.id}.'
              : 'Reminder scheduled for task ${task.id} at $at.',
          name: 'tasky.notifications',
        );
      }
    } catch (error, stackTrace) {
      developer.log(
        'Reminder refresh failed for task ${task.id}.',
        name: 'tasky.notifications',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// The time of the next reminder for [task], or null if it needs none.
  Future<DateTime?> nextReminderTime(Task task) async {
    if (!task.canHaveReminder) return null;

    final now = _clock();
    final due = task.dueDate!;

    if (!task.isRecurring) {
      return due.isAfter(now) ? due : null;
    }

    final stored = await _tasks.getOccurrences(task.id, task.userId);
    if (stored.isErr) {
      throw StateError(
        'Could not read reminder occurrences: ${stored.failureOrNull}',
      );
    }
    final records = stored.valueOrNull ?? <TaskOccurrence>[];
    final doneDays = <DateTime>{
      for (final occurrence in records)
        if (occurrence.isDone) occurrence.occurrenceDate.dateOnly,
    };

    final today = now.dateOnly;
    final candidates = _generator(
      task: task,
      startDate: today,
      endDate: today.addCalendarDays(_horizonDays),
      maxLimit: _horizonDays,
    );

    for (final candidate in candidates) {
      if (candidate.isAfter(now) && !doneDays.contains(candidate.dateOnly)) {
        return candidate;
      }
    }
    return null;
  }
}
