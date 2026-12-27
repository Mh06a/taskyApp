import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

/// Rebuilds every pending reminder from [tasks]. Call it at app start, after a
/// sync, and when the notification setting changes.
final class RescheduleAllReminders {
  const RescheduleAllReminders({
    required RefreshTaskReminder refreshTaskReminder,
  }) : _refresh = refreshTaskReminder;

  final RefreshTaskReminder _refresh;

  Future<Result<void>> call(List<Task> tasks) async {
    return _refresh.rescheduleAll(tasks);
  }
}
