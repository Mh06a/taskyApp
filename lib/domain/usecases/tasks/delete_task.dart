
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

final class DeleteTask {
  const DeleteTask(
    this._repository, {
    required Clock clock,
    RefreshTaskReminder? refreshReminder,
  }) : _clock = clock,
       _refreshReminder = refreshReminder;

  final TasksRepository _repository;
  final Clock _clock;
  final RefreshTaskReminder? _refreshReminder;

  Future<Result<void>> call(String id, String userId) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<void>(const ValidationFailure(ValidationError.invalidUserId));
    }

    final taskResult = await _repository.getTaskById(id, cleanUserId);
    final task = taskResult.valueOrNull;

    final now = _clock();
    final result = await _repository.deleteTask(id, cleanUserId, now);

    if (result.isOk && task != null) {
      await _refreshReminder?.call(task);
    }

    return result;
  }
}
