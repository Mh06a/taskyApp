import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';
import 'package:tasky/domain/usecases/tasks/generate_task_occurrences.dart';

/// Completes or reopens one occurrence of a recurring task, independently of
/// every other occurrence.
final class CompleteTaskOccurrence {
  const CompleteTaskOccurrence({
    required TasksRepository repository,
    required IdGenerator idGenerator,
    required Clock clock,
    RefreshTaskReminder? refreshReminder,
    GenerateTaskOccurrences generator = const GenerateTaskOccurrences(),
  }) : _repository = repository,
       _idGenerator = idGenerator,
       _clock = clock,
       _refreshReminder = refreshReminder,
       _generator = generator;

  final TasksRepository _repository;
  final IdGenerator _idGenerator;
  final Clock _clock;
  final RefreshTaskReminder? _refreshReminder;
  final GenerateTaskOccurrences _generator;

  Future<Result<TaskOccurrence>> call({
    required String parentTaskId,
    required String userId,
    required DateTime occurrenceDate,
    required bool isDone,
  }) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<TaskOccurrence>(
        const ValidationFailure(ValidationError.invalidUserId),
      );
    }

    final parentTaskResult = await _repository.getTaskById(
      parentTaskId,
      cleanUserId,
    );
    if (parentTaskResult.isErr) {
      return Err<TaskOccurrence>(parentTaskResult.failureOrNull!);
    }
    final parentTask = parentTaskResult.valueOrNull;
    if (parentTask == null || !parentTask.isRecurring) {
      return Err<TaskOccurrence>(NotFoundFailure(parentTaskId));
    }

    final targetDay = occurrenceDate.dateOnly;
    final isRealOccurrence = _generator(
      task: parentTask,
      startDate: targetDay,
      endDate: targetDay,
      maxLimit: 1,
    ).isNotEmpty;
    if (!isRealOccurrence) {
      return Err<TaskOccurrence>(
        const ValidationFailure(ValidationError.notAnOccurrenceDate),
      );
    }

    final now = _clock();
    final occurrencesResult = await _repository.getOccurrences(
      parentTaskId,
      cleanUserId,
    );
    if (occurrencesResult.isErr) {
      return Err<TaskOccurrence>(occurrencesResult.failureOrNull!);
    }

    final existing = (occurrencesResult.valueOrNull ?? <TaskOccurrence>[])
        .where((occurrence) => occurrence.occurrenceDate.dateOnly == targetDay)
        .firstOrNull;

    final TaskOccurrence occurrenceToSave;
    if (existing != null) {
      occurrenceToSave = isDone
          ? existing.markDone(now)
          : existing.markUndone(now);
    } else {
      occurrenceToSave = TaskOccurrence(
        id: _idGenerator.generate(),
        parentTaskId: parentTaskId,
        userId: cleanUserId,
        occurrenceDate: targetDay,
        completedAt: isDone ? now : null,
        updatedAt: now,
      );
    }

    final saveResult = await _repository.saveOccurrence(occurrenceToSave);
    if (saveResult.isErr) {
      return Err<TaskOccurrence>(saveResult.failureOrNull!);
    }

    await _refreshReminder?.call(parentTask);

    return Ok<TaskOccurrence>(occurrenceToSave);
  }
}
