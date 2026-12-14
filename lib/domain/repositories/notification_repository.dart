import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';
import 'package:tasky/domain/entities/task.dart';

abstract interface class NotificationRepository {
  /// Asks the OS for permission to show notifications.
  /// Returns whether notifications are allowed.
  Future<Result<bool>> requestPermission();

  /// Schedules the single pending reminder of [task] at [at], replacing any
  /// earlier one. Does nothing if notifications are turned off in settings.
  Future<Result<void>> scheduleReminder(Task task, DateTime at);

  Future<Result<void>> cancelReminder(String taskId);

  /// Makes [plans] the complete set of pending reminders: schedules each one
  /// and cancels every other pending reminder. With notifications turned off
  /// in settings, cancels everything.
  Future<Result<void>> rescheduleAllReminders(List<ReminderPlan> plans);
}
