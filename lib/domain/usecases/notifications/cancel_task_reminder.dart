import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';

final class CancelTaskReminder {
  const CancelTaskReminder(this._repository);

  final NotificationRepository _repository;

  Future<Result<void>> call(String taskId) =>
      _repository.cancelReminder(taskId);
}
