import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

/// Completes or reopens a one-off task. Recurring tasks are completed per
/// occurrence with `CompleteTaskOccurrence`.
final class ToggleTaskDone {
  const ToggleTaskDone({
    required TasksRepository repository,
    required Clock clock,
    RefreshTaskReminder? refreshReminder,
  }) : _repository = repository,
       _clock = clock,
       _refreshReminder = refreshReminder;

  final TasksRepository _repository;
  final Clock _clock;
  final RefreshTaskReminder? _refreshReminder;

  Future<Result<Task>> call(Task task) async {
    if (task.isRecurring) {
      return Err<Task>(
        const ValidationFailure(
          ValidationError.recurringTaskCannotBeCompletedDirectly,
        ),
      );
    }

    final now = _clock();
    final updated = task.isDone ? task.markUndone(now) : task.markDone(now);
    final saved = await _repository.updateTask(updated);

    if (saved.isOk) {
      await _refreshReminder?.call(updated);
    }

    return saved.map((_) => updated);
  }
}
