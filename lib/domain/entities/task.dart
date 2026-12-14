import 'package:equatable/equatable.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';

class Task extends Equatable {
  const Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.description = '',
    this.isImportant = false,
    this.dueDate,
    this.hasDueTime = false,
    this.completedAt,
    this.recurrenceRule,
    this.isDeleted = false,
    this.deletedAt,
  }) : assert(dueDate != null || !hasDueTime, 'hasDueTime requires a dueDate'),
       assert(userId.length > 0, 'userId cannot be empty');

  final String id;
  final String userId;
  final String title;
  final String description;
  final bool isImportant;
  final DateTime? dueDate;
  final bool hasDueTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final RecurrenceRule? recurrenceRule;
  final bool isDeleted;
  final DateTime? deletedAt;

  bool get isDone => completedAt != null;
  bool get isRecurring => recurrenceRule != null;
  bool get canHaveReminder =>
      dueDate != null && hasDueTime && !isDone && !isDeleted;

  /// The reminder time of a one-off task: its due date and time. A recurring
  /// task reminds at its next open occurrence instead (see `RefreshTaskReminder`).
  DateTime? get scheduledReminderTime {
    if (!canHaveReminder) return null;
    return dueDate;
  }

  /// Recurring tasks are never overdue themselves: each occurrence is judged
  /// on its own (see `TaskInstance.isOverdue`).
  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (isRecurring || isDone || due == null) return false;
    if (hasDueTime) return due.isBefore(now);
    return due.dateOnly.isBefore(now.dateOnly);
  }

  bool isDueToday(DateTime now) {
    final due = dueDate;
    if (due == null) return false;
    return due.dateOnly == now.dateOnly;
  }

  Task markDone(DateTime at) {
    return copyWith(completedAt: at, updatedAt: at);
  }

  Task markUndone(DateTime at) {
    return copyWith(completedAt: null, updatedAt: at);
  }

  Task markDeleted(DateTime at) {
    return copyWith(isDeleted: true, deletedAt: at, updatedAt: at);
  }

  Task markRestored(DateTime at) {
    return copyWith(isDeleted: false, deletedAt: null, updatedAt: at);
  }

  static const _unset = Object();

  Task copyWith({
    String? title,
    String? description,
    bool? isImportant,
    Object? dueDate = _unset,
    bool? hasDueTime,
    DateTime? updatedAt,
    Object? completedAt = _unset,
    Object? recurrenceRule = _unset,
    String? userId,
    bool? isDeleted,
    Object? deletedAt = _unset,
  }) {
    final newDueDate = identical(dueDate, _unset)
        ? this.dueDate
        : dueDate as DateTime?;

    return Task(
      id: id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      isImportant: isImportant ?? this.isImportant,
      dueDate: newDueDate,
      hasDueTime: newDueDate == null ? false : hasDueTime ?? this.hasDueTime,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: identical(completedAt, _unset)
          ? this.completedAt
          : completedAt as DateTime?,
      recurrenceRule: identical(recurrenceRule, _unset)
          ? this.recurrenceRule
          : recurrenceRule as RecurrenceRule?,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    description,
    isImportant,
    dueDate,
    hasDueTime,
    createdAt,
    updatedAt,
    completedAt,
    recurrenceRule,
    isDeleted,
    deletedAt,
  ];

  @override
  String toString() => 'Task($id, owner: $userId, $title, done: $isDone)';
}
