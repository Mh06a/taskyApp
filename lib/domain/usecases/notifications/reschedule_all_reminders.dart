import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';

final class RescheduleAllReminders {
  const RescheduleAllReminders(this._repository);

  final NotificationRepository _repository;

  Future<Result<void>> call(List<Task> tasks) =>
      _repository.rescheduleAllReminders(tasks);
}
