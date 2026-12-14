import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/tasks/generate_task_occurrences.dart';

/// Turns stored tasks and occurrence records into the items the user sees.
///
/// One-off tasks are always included, dated or not. Recurring tasks are
/// expanded into one instance per occurrence date between [from] and [to].
final class GetTaskInstances {
  const GetTaskInstances({
    required TasksRepository repository,
    GenerateTaskOccurrences generator = const GenerateTaskOccurrences(),
  }) : _repository = repository,
       _generator = generator;

  static const int _maxOccurrencesPerTask = 366;

  final TasksRepository _repository;
  final GenerateTaskOccurrences _generator;

  Future<Result<List<TaskInstance>>> call({
    required String userId,
    required DateTime from,
    required DateTime to,
  }) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<List<TaskInstance>>(
        const ValidationFailure(ValidationError.invalidUserId),
      );
    }

    final tasks = await _repository.getTasks(cleanUserId);
    if (tasks.isErr) return Err<List<TaskInstance>>(tasks.failureOrNull!);

    final occurrences = await _repository.getUserOccurrences(cleanUserId);
    if (occurrences.isErr) {
      return Err<List<TaskInstance>>(occurrences.failureOrNull!);
    }

    return Ok<List<TaskInstance>>(
      build(
        tasks.valueOrNull ?? <Task>[],
        occurrences.valueOrNull ?? <TaskOccurrence>[],
        from: from,
        to: to,
      ),
    );
  }

  /// The pure part of [call], usable when the data is already loaded.
  List<TaskInstance> build(
    List<Task> tasks,
    List<TaskOccurrence> occurrences, {
    required DateTime from,
    required DateTime to,
  }) {
    final recordsByTask = <String, Map<DateTime, TaskOccurrence>>{};
    for (final occurrence in occurrences) {
      if (occurrence.isDeleted) continue;
      final records = recordsByTask.putIfAbsent(
        occurrence.parentTaskId,
        () => <DateTime, TaskOccurrence>{},
      );
      records[occurrence.occurrenceDate.dateOnly] = occurrence;
    }

    final instances = <TaskInstance>[];
    for (final task in tasks) {
      if (task.isDeleted) continue;

      if (!task.isRecurring) {
        instances.add(TaskInstance(task: task, date: task.dueDate));
        continue;
      }

      final records = recordsByTask[task.id];
      final dates = _generator(
        task: task,
        startDate: from,
        endDate: to,
        maxLimit: _maxOccurrencesPerTask,
      );
      for (final date in dates) {
        instances.add(
          TaskInstance(
            task: task,
            date: date,
            occurrence: records?[date.dateOnly],
          ),
        );
      }
    }
    return instances;
  }
}
