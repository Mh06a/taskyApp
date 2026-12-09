import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class RestoreTask {
  const RestoreTask(
    this._repository, {
    required Clock clock,
    NotificationRepository? notificationRepository,
  })  : _clock = clock,
        _notificationRepository = notificationRepository;

  final TasksRepository _repository;
  final Clock _clock;
  final NotificationRepository? _notificationRepository;

  Future<Result<void>> call(Task deletedTask) async {
    final now = _clock();
    final result = await _repository.restoreTask(deletedTask.id, now);

    if (result.isOk &&
        _notificationRepository != null &&
        deletedTask.canHaveReminder &&
        !deletedTask.isDone) {
      try {
        await _notificationRepository.scheduleReminder(deletedTask);
      } catch (_) {
        // Notification failure must not cause task restoration to fail.
      }
    }

    return result;
  }
}
