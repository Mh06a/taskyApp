import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';

abstract interface class NotificationRepository {
  /// Schedules a single reminder at task's scheduled reminder time.
  Future<Result<void>> scheduleReminder(Task task);

  /// Cancels an existing reminder for the specified task ID.
  Future<Result<void>> cancelReminder(String taskId);

  /// Reschedules reminders for all provided active tasks.
  Future<Result<void>> rescheduleAllReminders(List<Task> tasks);
}
