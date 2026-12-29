import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';

final class AddTask {
  const AddTask({
    required TasksRepository repository,
    required IdGenerator idGenerator,
    required Clock clock,
    RefreshTaskReminder? refreshReminder,
  }) : _repository = repository,
       _idGenerator = idGenerator,
       _clock = clock,
       _refreshReminder = refreshReminder;

  final TasksRepository _repository;
  final IdGenerator _idGenerator;
  final Clock _clock;
  final RefreshTaskReminder? _refreshReminder;

  Future<Result<Task>> call({
    required String title,
    required String userId,
    String description = '',
    bool isImportant = false,
    DateTime? dueDate,
    bool hasDueTime = false,
    RecurrenceRule? recurrenceRule,
  }) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<Task>(const ValidationFailure(ValidationError.invalidUserId));
    }

    final cleanTitle = title.trim();
    final cleanDescription = description.trim();

    final error =
        Validators.taskTitle(cleanTitle) ??
        Validators.taskDescription(cleanDescription) ??
        (recurrenceRule == null
            ? null
            : Validators.recurrence(
                dueDate: dueDate,
                endDate: recurrenceRule.endDate,
              ));
    if (error != null) return Err<Task>(ValidationFailure(error));

    final now = _clock();
    final task = Task(
      id: _idGenerator.generate(),
      userId: cleanUserId,
      title: cleanTitle,
      description: cleanDescription,
      isImportant: isImportant,
      dueDate: dueDate,
      hasDueTime: dueDate != null && hasDueTime,
      createdAt: now,
      updatedAt: now,
      recurrenceRule: recurrenceRule,
    );

    final saved = await _repository.addTask(task);
    if (saved.isErr) return Err<Task>(saved.failureOrNull!);

    await _refreshReminder?.call(task);

    return Ok<Task>(task);
  }
}
