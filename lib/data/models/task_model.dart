import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/tasks_table.dart';
import 'package:tasky/data/models/recurrence_rule_model.dart';
import 'package:tasky/domain/entities/task.dart';

final class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.createdAt,
    required super.updatedAt,
    super.description,
    super.isImportant,
    super.dueDate,
    super.hasDueTime,
    super.completedAt,
    super.recurrenceRule,
    super.isDeleted,
    super.deletedAt,
  });

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      userId: task.userId,
      title: task.title,
      description: task.description,
      isImportant: task.isImportant,
      dueDate: task.dueDate,
      hasDueTime: task.hasDueTime,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      completedAt: task.completedAt,
      recurrenceRule: task.recurrenceRule,
      isDeleted: task.isDeleted,
      deletedAt: task.deletedAt,
    );
  }

  factory TaskModel.fromMap(Map<String, Object?> map) {
    final rawUserId = map[TasksTable.userId] as String?;
    if (rawUserId == null || rawUserId.trim().isEmpty) {
      throw const StorageException(
        'Database record corrupted: missing user_id in tasks.',
      );
    }

    final dueDate = _dateFrom(map[TasksTable.dueDate]);
    final completedAt = _dateFrom(map[TasksTable.completedAt]);
    final deletedAt = _dateFrom(map[TasksTable.deletedAt]);
    final createdAtMs = map[TasksTable.createdAt] as int;
    final updatedAtMs = (map[TasksTable.updatedAt] as int?) ?? createdAtMs;

    final ruleString = map[TasksTable.recurrenceRule] as String?;
    final recurrenceRule = RecurrenceRuleModel.fromJsonString(ruleString);

    return TaskModel(
      id: map[TasksTable.id] as String,
      userId: rawUserId,
      title: map[TasksTable.title] as String,
      description: map[TasksTable.description] as String? ?? '',
      isImportant: (map[TasksTable.isImportant] as int? ?? 0) == 1,
      dueDate: dueDate,
      hasDueTime:
          dueDate != null && (map[TasksTable.hasDueTime] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs),
      completedAt: completedAt,
      recurrenceRule: recurrenceRule,
      isDeleted: (map[TasksTable.isDeleted] as int? ?? 0) == 1,
      deletedAt: deletedAt,
    );
  }

  Task toEntity() {
    return Task(
      id: id,
      userId: userId,
      title: title,
      description: description,
      isImportant: isImportant,
      dueDate: dueDate,
      hasDueTime: hasDueTime,
      createdAt: createdAt,
      updatedAt: updatedAt,
      completedAt: completedAt,
      recurrenceRule: recurrenceRule,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
    );
  }

  Map<String, Object?> toMap() {
    final ruleModel = recurrenceRule != null
        ? RecurrenceRuleModel.fromEntity(recurrenceRule!)
        : null;

    return {
      TasksTable.id: id,
      TasksTable.userId: userId,
      TasksTable.title: title,
      TasksTable.description: description,
      TasksTable.isImportant: isImportant ? 1 : 0,
      TasksTable.dueDate: dueDate?.millisecondsSinceEpoch,
      TasksTable.hasDueTime: hasDueTime ? 1 : 0,
      TasksTable.reminderTime: scheduledReminderTime?.millisecondsSinceEpoch,
      TasksTable.createdAt: createdAt.millisecondsSinceEpoch,
      TasksTable.updatedAt: updatedAt.millisecondsSinceEpoch,
      TasksTable.completedAt: completedAt?.millisecondsSinceEpoch,
      TasksTable.recurrenceRule: ruleModel?.toJsonString(),
      TasksTable.isDeleted: isDeleted ? 1 : 0,
      TasksTable.deletedAt: deletedAt?.millisecondsSinceEpoch,
    };
  }

  static DateTime? _dateFrom(Object? milliseconds) {
    if (milliseconds == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(milliseconds as int);
  }
}
