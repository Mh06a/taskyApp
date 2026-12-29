import 'dart:developer' as developer;

import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/tasks/generate_task_occurrences.dart';

/// Keeps the pending reminders of a task in step with the task.
///
/// A one-off task reminds at its due time. A recurring task reminds at its next
/// occurrences that have not been completed within the rolling horizon, so
/// reminders keep arriving when the app is not opened between dates. Reminders are best effort: this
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
  static const int maxPending = 60;

  final TasksRepository _tasks;
  final NotificationRepository _notifications;
  final Clock _clock;
  final GenerateTaskOccurrences _generator;

  Future<void> call(Task task) async {
    try {
      final tasksResult = await _tasks.getTasks(task.userId);
      if (tasksResult.isErr) {
        throw StateError('Could not read tasks: ${tasksResult.failureOrNull}');
      }
      final result = await rescheduleAll(tasksResult.valueOrNull ?? <Task>[]);
      if (result.isErr) {
        developer.log(
          'Could not reconcile pending reminders.',
          name: 'tasky.notifications',
          error: result.failureOrNull,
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

  Future<Result<void>> rescheduleAll(List<Task> tasks) async {
    final plans = <ReminderPlan>[];
    for (final task in tasks) {
      for (final at in await upcomingReminderTimes(task)) {
        plans.add(ReminderPlan(task: task, at: at));
      }
    }
    plans.sort((a, b) => a.at.compareTo(b.at));
    return _notifications.rescheduleAllReminders(
      plans.take(maxPending).toList(),
    );
  }

  /// The times of the next reminders for [task], soonest first. Empty if it
  /// needs none.
  Future<List<DateTime>> upcomingReminderTimes(Task task) async {
    if (!task.canHaveReminder) return const [];

    final now = _clock();
    final due = task.dueDate!;

    if (!task.isRecurring) {
      return due.isAfter(now) ? [due] : const [];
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
        if (occurrence.isDone || occurrence.isDeleted)
          occurrence.occurrenceDate.dateOnly,
    };

    final today = now.dateOnly;
    final candidates = _generator(
      task: task,
      startDate: today,
      endDate: today.addCalendarDays(_horizonDays),
      maxLimit: _horizonDays,
    );

    return candidates
        .where((at) => at.isAfter(now) && !doneDays.contains(at.dateOnly))
        .toList();
  }
}
