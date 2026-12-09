import 'package:equatable/equatable.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';

class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.description = '',
    this.isImportant = false,
    this.dueDate,
    this.hasDueTime = false,
    this.reminderTime,
    this.completedAt,
    this.recurrenceRule,
    this.userId,
    this.isDeleted = false,
    this.deletedAt,
  }) : assert(dueDate != null || !hasDueTime, 'hasDueTime requires a dueDate');

  final String id;
  final String title;
  final String description;
  final bool isImportant;
  final DateTime? dueDate;
  final bool hasDueTime;
  final DateTime? reminderTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final RecurrenceRule? recurrenceRule;
  final String? userId;
  final bool isDeleted;
  final DateTime? deletedAt;

  bool get isDone => completedAt != null;
  bool get isRecurring => recurrenceRule != null;
  bool get canHaveReminder => dueDate != null && hasDueTime;

  DateTime? get scheduledReminderTime {
    if (!canHaveReminder) return null;
    return reminderTime ?? dueDate;
  }

  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (isDone || due == null) return false;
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
    Object? reminderTime = _unset,
    DateTime? updatedAt,
    Object? completedAt = _unset,
    Object? recurrenceRule = _unset,
    Object? userId = _unset,
    bool? isDeleted,
    Object? deletedAt = _unset,
  }) {
    final newDueDate = identical(dueDate, _unset)
        ? this.dueDate
        : dueDate as DateTime?;

    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isImportant: isImportant ?? this.isImportant,
      dueDate: newDueDate,
      hasDueTime: newDueDate == null
          ? false
          : hasDueTime ?? this.hasDueTime,
      reminderTime: identical(reminderTime, _unset)
          ? this.reminderTime
          : reminderTime as DateTime?,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: identical(completedAt, _unset)
          ? this.completedAt
          : completedAt as DateTime?,
      recurrenceRule: identical(recurrenceRule, _unset)
          ? this.recurrenceRule
          : recurrenceRule as RecurrenceRule?,
      userId:
          identical(userId, _unset) ? this.userId : userId as String?,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        isImportant,
        dueDate,
        hasDueTime,
        reminderTime,
        createdAt,
        updatedAt,
        completedAt,
        recurrenceRule,
        userId,
        isDeleted,
        deletedAt,
      ];

  @override
  String toString() => 'Task($id, $title, done: $isDone, important: $isImportant)';
}
