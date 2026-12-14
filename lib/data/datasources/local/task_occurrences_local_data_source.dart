import 'package:tasky/data/models/task_occurrence_model.dart';

abstract interface class TaskOccurrencesLocalDataSource {
  /// Occurrence records of one task that are not deleted.
  Future<List<TaskOccurrenceModel>> getOccurrences(
    String parentTaskId,
    String userId,
  );

  /// Records of all tasks of [userId] that are not deleted.
  Future<List<TaskOccurrenceModel>> getActiveOccurrencesForUser(String userId);

  /// Every record of [userId], deleted ones included, so deletions can sync.
  Future<List<TaskOccurrenceModel>> getAllOccurrencesForUser(String userId);

  /// Saves the record for the occurrence's day. If a record for the same task
  /// and day already exists (even a deleted one) it is overwritten and takes
  /// over the incoming id, so there is never more than one per day.
  Future<void> saveOccurrence(TaskOccurrenceModel occurrence);
}
