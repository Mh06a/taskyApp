import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/task_occurrences_table.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';

final class TaskOccurrenceModel extends TaskOccurrence {
  const TaskOccurrenceModel({
    required super.id,
    required super.parentTaskId,
    required super.userId,
    required super.occurrenceDate,
    required super.updatedAt,
    super.completedAt,
    super.isDeleted = false,
  });

  factory TaskOccurrenceModel.fromEntity(TaskOccurrence occurrence) {
    return TaskOccurrenceModel(
      id: occurrence.id,
      parentTaskId: occurrence.parentTaskId,
      userId: occurrence.userId,
      occurrenceDate: occurrence.occurrenceDate,
      updatedAt: occurrence.updatedAt,
      completedAt: occurrence.completedAt,
      isDeleted: occurrence.isDeleted,
    );
  }

  factory TaskOccurrenceModel.fromMap(Map<String, Object?> map) {
    final rawUserId = map[TaskOccurrencesTable.userId] as String?;
    if (rawUserId == null || rawUserId.trim().isEmpty) {
      throw const StorageException(
        'Database record corrupted: missing user_id in task_occurrences.',
      );
    }

    final completedAtMs = map[TaskOccurrencesTable.completedAt] as int?;
    return TaskOccurrenceModel(
      id: map[TaskOccurrencesTable.id] as String,
      parentTaskId: map[TaskOccurrencesTable.parentTaskId] as String,
      userId: rawUserId,
      occurrenceDate: DateTime.fromMillisecondsSinceEpoch(
        map[TaskOccurrencesTable.occurrenceDate] as int,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map[TaskOccurrencesTable.updatedAt] as int,
      ),
      completedAt: completedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(completedAtMs)
          : null,
      isDeleted: (map[TaskOccurrencesTable.isDeleted] as int? ?? 0) == 1,
    );
  }

  TaskOccurrence toEntity() {
    return TaskOccurrence(
      id: id,
      parentTaskId: parentTaskId,
      userId: userId,
      occurrenceDate: occurrenceDate,
      updatedAt: updatedAt,
      completedAt: completedAt,
      isDeleted: isDeleted,
    );
  }

  Map<String, Object?> toMap({String? userId}) {
    return {
      TaskOccurrencesTable.id: id,
      TaskOccurrencesTable.parentTaskId: parentTaskId,
      TaskOccurrencesTable.userId: userId ?? this.userId,
      TaskOccurrencesTable.occurrenceDate:
          occurrenceDate.millisecondsSinceEpoch,
      TaskOccurrencesTable.updatedAt: updatedAt.millisecondsSinceEpoch,
      TaskOccurrencesTable.completedAt: completedAt?.millisecondsSinceEpoch,
      TaskOccurrencesTable.isDeleted: isDeleted ? 1 : 0,
    };
  }
}
