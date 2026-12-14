import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';

final class ScheduleTaskReminder {
  const ScheduleTaskReminder(this._repository);

  final NotificationRepository _repository;

  Future<Result<void>> call(Task task, DateTime at) {
    return _repository.scheduleReminder(task, at);
  }
}
