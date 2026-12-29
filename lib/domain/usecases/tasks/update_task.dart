import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

final class UpdateTask {
  const UpdateTask({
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
    final cleanUserId = task.userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<Task>(const ValidationFailure(ValidationError.invalidUserId));
    }

    var cleaned = task.copyWith(
      title: task.title.trim(),
      description: task.description.trim(),
      updatedAt: _clock(),
    );

    final rule = cleaned.recurrenceRule;
    final error =
        Validators.taskTitle(cleaned.title) ??
        Validators.taskDescription(cleaned.description) ??
        (rule == null
            ? null
            : Validators.recurrence(
                dueDate: cleaned.dueDate,
                endDate: rule.endDate,
              ));
    if (error != null) return Err<Task>(ValidationFailure(error));

    // A recurring task is never "done" itself; each occurrence has its own
    // state. This also covers a done one-off task that becomes recurring.
    if (cleaned.isRecurring && cleaned.isDone) {
      cleaned = cleaned.copyWith(completedAt: null);
    }

    final saved = await _repository.updateTask(cleaned);
    if (saved.isErr) return Err<Task>(saved.failureOrNull!);

    await _refreshReminder?.call(cleaned);

    return Ok<Task>(cleaned);
  }
}
