abstract final class TasksTable {
  static const String name = 'tasks';
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String title = 'title';
  static const String description = 'description';
  static const String isImportant = 'is_important';
  static const String priority = 'priority'; // Legacy column name for migration
  static const String dueDate = 'due_date';
  static const String hasDueTime = 'has_due_time';
  static const String reminderTime = 'reminder_time';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String completedAt = 'completed_at';
  static const String recurrenceRule = 'recurrence_rule';
  static const String isDeleted = 'is_deleted';
  static const String deletedAt = 'deleted_at';
}
