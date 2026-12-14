import 'dart:async';

import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/guard.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/data/datasources/local/task_occurrences_local_data_source.dart';
import 'package:tasky/data/datasources/local/tasks_local_data_source.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class TasksRepositoryImpl implements TasksRepository {
  const TasksRepositoryImpl(this._tasksDataSource, this._occurrencesDataSource);

  final TasksLocalDataSource _tasksDataSource;
  final TaskOccurrencesLocalDataSource _occurrencesDataSource;

  @override
  Future<Result<List<Task>>> getTasks(String userId) {
    return guard<List<Task>>(() async {
      final models = await _tasksDataSource.getTasks(userId);
      return models.map((model) => model.toEntity()).toList(growable: true);
    });
  }

  @override
  Stream<Result<List<Task>>> watchTasks(String userId) {
    return _tasksDataSource
        .watchTasks(userId)
        .transform(
          StreamTransformer<List<TaskModel>, Result<List<Task>>>.fromHandlers(
            handleData: (models, sink) {
              sink.add(
                Ok<List<Task>>(
                  models.map((m) => m.toEntity()).toList(growable: true),
                ),
              );
            },
            handleError: (error, stackTrace, sink) {
              sink.add(Err<List<Task>>(mapErrorToFailure(error)));
            },
          ),
        );
  }

  @override
  Future<Result<Task?>> getTaskById(String id, String userId) {
    return guard<Task?>(() async {
      final model = await _tasksDataSource.getTaskById(id, userId);
      return model?.toEntity();
    });
  }

  @override
  Future<Result<void>> addTask(Task task) {
    return guard<void>(
      () => _tasksDataSource.insertTask(TaskModel.fromEntity(task)),
    );
  }

  @override
  Future<Result<void>> updateTask(Task task) async {
    final result = await guard<bool>(
      () => _tasksDataSource.updateTask(TaskModel.fromEntity(task)),
    );
    return result.when<Result<void>>(
      ok: (found) =>
          found ? const Ok<void>(null) : Err<void>(NotFoundFailure(task.id)),
      err: Err<void>.new,
    );
  }

  @override
  Future<Result<void>> deleteTask(
    String id,
    String userId,
    DateTime deletedAt,
  ) async {
    final result = await guard<bool>(
      () => _tasksDataSource.deleteTask(id, userId, deletedAt),
    );
    return result.when<Result<void>>(
      ok: (found) =>
          found ? const Ok<void>(null) : Err<void>(NotFoundFailure(id)),
      err: Err<void>.new,
    );
  }

  @override
  Future<Result<void>> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  ) async {
    final result = await guard<bool>(
      () => _tasksDataSource.restoreTask(id, userId, restoredAt),
    );
    return result.when<Result<void>>(
      ok: (found) =>
          found ? const Ok<void>(null) : Err<void>(NotFoundFailure(id)),
      err: Err<void>.new,
    );
  }

  @override
  Future<Result<List<TaskOccurrence>>> getOccurrences(
    String parentTaskId,
    String userId,
  ) {
    return guard<List<TaskOccurrence>>(() async {
      final models = await _occurrencesDataSource.getOccurrences(
        parentTaskId,
        userId,
      );
      return models.map((m) => m.toEntity()).toList();
    });
  }

  @override
  Future<Result<void>> saveOccurrence(TaskOccurrence occurrence) {
    return guard<void>(
      () => _occurrencesDataSource.saveOccurrence(
        TaskOccurrenceModel.fromEntity(occurrence),
      ),
    );
  }

  @override
  Future<Result<List<TaskOccurrence>>> getUserOccurrences(String userId) {
    return guard<List<TaskOccurrence>>(() async {
      final models = await _occurrencesDataSource.getActiveOccurrencesForUser(
        userId,
      );
      return models.map((m) => m.toEntity()).toList();
    });
  }
}
