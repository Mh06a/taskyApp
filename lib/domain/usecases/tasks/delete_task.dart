import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class DeleteTask {
  const DeleteTask(
    this._repository, {
    required Clock clock,
    NotificationRepository? notificationRepository,
  })  : _clock = clock,
        _notificationRepository = notificationRepository;

  final TasksRepository _repository;
  final Clock _clock;
  final NotificationRepository? _notificationRepository;

  Future<Result<void>> call(String id) async {
    final now = _clock();
    final result = await _repository.deleteTask(id, now);

    if (result.isOk && _notificationRepository != null) {
      try {
        await _notificationRepository.cancelReminder(id);
      } catch (_) {
        // Notification failure must not cause task deletion to fail.
      }
    }

    return result;
  }
}
