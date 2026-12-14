import 'package:equatable/equatable.dart';

class TaskOccurrence extends Equatable {
  const TaskOccurrence({
    required this.id,
    required this.parentTaskId,
    required this.userId,
    required this.occurrenceDate,
    required this.updatedAt,
    this.completedAt,
    this.isDeleted = false,
  }) : assert(userId.length > 0, 'userId cannot be empty');

  final String id;
  final String parentTaskId;
  final String userId;
  final DateTime occurrenceDate;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final bool isDeleted;

  bool get isDone => completedAt != null;

  static const _unset = Object();

  TaskOccurrence markDone(DateTime at) {
    return copyWith(completedAt: at, updatedAt: at);
  }

  TaskOccurrence markUndone(DateTime at) {
    return copyWith(completedAt: null, updatedAt: at);
  }

  TaskOccurrence copyWith({
    String? id,
    String? parentTaskId,
    String? userId,
    DateTime? occurrenceDate,
    Object? completedAt = _unset,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return TaskOccurrence(
      id: id ?? this.id,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      userId: userId ?? this.userId,
      occurrenceDate: occurrenceDate ?? this.occurrenceDate,
      completedAt: identical(completedAt, _unset)
          ? this.completedAt
          : completedAt as DateTime?,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [
    id,
    parentTaskId,
    userId,
    occurrenceDate,
    completedAt,
    updatedAt,
    isDeleted,
  ];

  @override
  String toString() =>
      'TaskOccurrence(id: $id, parent: $parentTaskId, owner: $userId, date: $occurrenceDate, done: $isDone)';
}
