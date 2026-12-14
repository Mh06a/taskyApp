import 'package:tasky/domain/entities/reminder_plan.dart';
import 'package:tasky/domain/entities/task.dart';

abstract interface class NotificationLocalDataSource {
  /// Asks the OS for permission. Returns whether notifications are allowed.
  Future<bool> requestPermission();

  /// Schedules the one pending notification of [task] at [at].
  /// Does nothing when notifications are disabled in the app settings.
  Future<void> scheduleReminder(Task task, DateTime at);

  Future<void> cancelReminder(String taskId);

  /// Makes [plans] the complete set of pending notifications.
  Future<void> replaceAllReminders(List<ReminderPlan> plans);
}
