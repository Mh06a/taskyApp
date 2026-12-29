import 'package:tasky/data/models/task_model.dart';

abstract interface class TasksLocalDataSource {
  /// Tasks of [userId] that are not deleted, newest first.
  Future<List<TaskModel>> getTasks(String userId);

  /// Emits the task list now and again after every change for [userId].
  Stream<List<TaskModel>> watchTasks(String userId);

  /// A task that is not deleted, or null.
  Future<TaskModel?> getTaskById(String id, String userId);

  /// Throws if the id already exists for another user, or for a deleted task.
  Future<void> insertTask(TaskModel task);

  /// Updates a task that is not deleted. Returns false if there is none, so a
  /// stale copy can never bring a deleted task back.
  Future<bool> updateTask(TaskModel task);

  /// Soft-deletes a task and its occurrences. Returns false if the task is
  /// missing or already deleted.
  Future<bool> deleteTask(String id, String userId, DateTime deletedAt);

  Future<bool> restoreTask(String id, String userId, DateTime restoredAt);

  /// Every row of [userId], deleted ones included, so deletions can sync.
  Future<List<TaskModel>> getPendingSyncTasks(String userId);

  /// Writes rows received from the cloud as they are, deleted ones included.
  Future<void> upsertTasks(String userId, List<TaskModel> tasks);
}
