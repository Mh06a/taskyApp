import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class ToggleTaskDone {
  const ToggleTaskDone({
    required TasksRepository repository,
    required Clock clock,
    NotificationRepository? notificationRepository,
  })  : _repository = repository,
        _clock = clock,
        _notificationRepository = notificationRepository;

  final TasksRepository _repository;
  final Clock _clock;
  final NotificationRepository? _notificationRepository;

  Future<Result<Task>> call(Task task) async {
    final now = _clock();
    final updated = task.isDone ? task.markUndone(now) : task.markDone(now);
    final saved = await _repository.updateTask(updated);

    if (saved.isOk && _notificationRepository != null) {
      try {
        if (updated.isDone) {
          await _notificationRepository.cancelReminder(updated.id);
        } else if (updated.canHaveReminder) {
          await _notificationRepository.scheduleReminder(updated);
        }
      } catch (_) {
        // Notification failure must not cause task completion toggle to fail.
      }
    }

    return saved.map((_) => updated);
  }
}
