import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';

abstract interface class TasksRepository {
  /// Tasks of [userId] that are not deleted.
  Future<Result<List<Task>>> getTasks(String userId);

  Stream<Result<List<Task>>> watchTasks(String userId);

  /// A task that is not deleted, or null.
  Future<Result<Task?>> getTaskById(String id, String userId);

  Future<Result<void>> addTask(Task task);

  /// Fails with `NotFoundFailure` if the task does not exist, is deleted, or is
  /// not owned by [task.userId]. A deleted task is only brought back by
  /// [restoreTask], never by an update from a stale copy.
  Future<Result<void>> updateTask(Task task);

  /// Soft-deletes a task owned by [userId] using [deletedAt] timestamp.
  /// Fails with `NotFoundFailure` if it is missing or already deleted.
  Future<Result<void>> deleteTask(String id, String userId, DateTime deletedAt);

  /// Restores a soft-deleted task owned by [userId] using [restoredAt] timestamp.
  Future<Result<void>> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  );

  // --- Task Occurrences ---

  /// Occurrence records of one recurring task that are not deleted.
  Future<Result<List<TaskOccurrence>>> getOccurrences(
    String parentTaskId,
    String userId,
  );

  /// Occurrence records of all tasks of [userId] that are not deleted.
  Future<Result<List<TaskOccurrence>>> getUserOccurrences(String userId);

  /// Creates or updates the record for the occurrence's day. At most one record
  /// exists per task and day.
  Future<Result<void>> saveOccurrence(TaskOccurrence occurrence);
}
