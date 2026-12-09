import 'package:equatable/equatable.dart';

class TaskOccurrence extends Equatable {
  const TaskOccurrence({
    required this.id,
    required this.parentTaskId,
    required this.occurrenceDate,
    required this.updatedAt,
    this.completedAt,
    this.isDeleted = false,
  });

  final String id;
  final String parentTaskId;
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
    DateTime? occurrenceDate,
    Object? completedAt = _unset,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return TaskOccurrence(
      id: id ?? this.id,
      parentTaskId: parentTaskId ?? this.parentTaskId,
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
        occurrenceDate,
        completedAt,
        updatedAt,
        isDeleted,
      ];

  @override
  String toString() =>
      'TaskOccurrence(id: $id, parent: $parentTaskId, date: $occurrenceDate, done: $isDone)';
}
