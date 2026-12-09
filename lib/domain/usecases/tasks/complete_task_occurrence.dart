import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class CompleteTaskOccurrence {
  const CompleteTaskOccurrence({
    required TasksRepository repository,
    required IdGenerator idGenerator,
    required Clock clock,
  })  : _repository = repository,
        _idGenerator = idGenerator,
        _clock = clock;

  final TasksRepository _repository;
  final IdGenerator _idGenerator;
  final Clock _clock;

  Future<Result<TaskOccurrence>> call({
    required String parentTaskId,
    required DateTime occurrenceDate,
    required bool isDone,
  }) async {
    final now = _clock();
    final occurrencesResult =
        await _repository.getOccurrences(parentTaskId);
    if (occurrencesResult.isErr) {
      return Err<TaskOccurrence>(occurrencesResult.failureOrNull!);
    }

    final targetDateOnly = occurrenceDate.dateOnly;
    final existingOccurrences = occurrencesResult.valueOrNull ?? [];
    final existingIndex = existingOccurrences.indexWhere(
      (occ) => occ.occurrenceDate.dateOnly == targetDateOnly,
    );

    final TaskOccurrence occurrenceToSave;
    if (existingIndex >= 0) {
      final existing = existingOccurrences[existingIndex];
      occurrenceToSave = isDone
          ? existing.markDone(now)
          : existing.markUndone(now);
    } else {
      occurrenceToSave = TaskOccurrence(
        id: _idGenerator.generate(),
        parentTaskId: parentTaskId,
        occurrenceDate: targetDateOnly,
        completedAt: isDone ? now : null,
        updatedAt: now,
      );
    }

    final saveResult = await _repository.saveOccurrence(occurrenceToSave);
    return saveResult.map((_) => occurrenceToSave);
  }
}
