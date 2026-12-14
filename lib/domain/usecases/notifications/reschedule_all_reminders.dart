import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

/// Rebuilds every pending reminder from [tasks]. Call it at app start, after a
/// sync, and when the notification setting changes.
final class RescheduleAllReminders {
  const RescheduleAllReminders({
    required RefreshTaskReminder refreshTaskReminder,
    required NotificationRepository notificationRepository,
  }) : _refresh = refreshTaskReminder,
       _notifications = notificationRepository;

  final RefreshTaskReminder _refresh;
  final NotificationRepository _notifications;

  Future<Result<void>> call(List<Task> tasks) async {
    final plans = <ReminderPlan>[];
    for (final task in tasks) {
      final at = await _refresh.nextReminderTime(task);
      if (at != null) plans.add(ReminderPlan(task: task, at: at));
    }
    return _notifications.rescheduleAllReminders(plans);
  }
}
