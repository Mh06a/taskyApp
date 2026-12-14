import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

final class RestoreTask {
  const RestoreTask(
    this._repository, {
    required Clock clock,
    RefreshTaskReminder? refreshReminder,
  }) : _clock = clock,
       _refreshReminder = refreshReminder;

  final TasksRepository _repository;
  final Clock _clock;
  final RefreshTaskReminder? _refreshReminder;

  Future<Result<void>> call(Task deletedTask) async {
    final cleanUserId = deletedTask.userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<void>(const ValidationFailure(ValidationError.invalidUserId));
    }

    final now = _clock();
    final result = await _repository.restoreTask(
      deletedTask.id,
      cleanUserId,
      now,
    );

    if (result.isOk) {
      await _refreshReminder?.call(deletedTask.markRestored(now));
    }

    return result;
  }
}
