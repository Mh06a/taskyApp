import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class UpdateTask {
  const UpdateTask({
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
    final cleaned = task.copyWith(
      title: task.title.trim(),
      description: task.description.trim(),
      updatedAt: _clock(),
    );

    final error = Validators.taskTitle(cleaned.title) ??
        Validators.taskDescription(cleaned.description);
    if (error != null) return Err<Task>(ValidationFailure(error));

    final saved = await _repository.updateTask(cleaned);
    if (saved.isErr) return Err<Task>(saved.failureOrNull!);

    if (_notificationRepository != null) {
      try {
        if (cleaned.isDone || cleaned.isDeleted || !cleaned.canHaveReminder) {
          await _notificationRepository.cancelReminder(cleaned.id);
        } else {
          await _notificationRepository.scheduleReminder(cleaned);
        }
      } catch (_) {
        // Notification failure must not cause task update to fail.
      }
    }

    return Ok<Task>(cleaned);
  }
}
