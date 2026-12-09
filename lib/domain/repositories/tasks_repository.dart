import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';

abstract interface class TasksRepository {
  Future<Result<List<Task>>> getTasks(String userId);

  Stream<Result<List<Task>>> watchTasks(String userId);

  Future<Result<Task?>> getTaskById(String id);

  Future<Result<void>> addTask(Task task);

  /// Fails with `NotFoundFailure` if the task does not exist.
  Future<Result<void>> updateTask(Task task);

  /// Soft-deletes a task by ID using [deletedAt] timestamp.
  Future<Result<void>> deleteTask(String id, DateTime deletedAt);

  /// Restores a soft-deleted task by ID using [restoredAt] timestamp.
  Future<Result<void>> restoreTask(String id, DateTime restoredAt);

  Future<Result<void>> deleteAllTasks(String userId);

  // --- Task Occurrences ---

  Future<Result<List<TaskOccurrence>>> getOccurrences(String parentTaskId);

  Future<Result<void>> saveOccurrence(TaskOccurrence occurrence);

  Future<Result<void>> deleteOccurrence(String id);

  // --- Cloud Sync Helpers ---

  Future<Result<List<Task>>> getPendingSyncTasks(String userId);

  Future<Result<void>> upsertTasks(List<Task> tasks);
}
