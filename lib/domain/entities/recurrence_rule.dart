import 'package:equatable/equatable.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';

class RecurrenceRule extends Equatable {
  RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    List<int>? daysOfWeek,
    this.endDate,
    this.occurrenceCount,
  }) : daysOfWeek = daysOfWeek != null ? List.unmodifiable(daysOfWeek) : null {
    if (interval <= 0) {
      throw ArgumentError('Interval must be positive');
    }
    if (occurrenceCount != null && occurrenceCount! <= 0) {
      throw ArgumentError('Occurrence count must be positive');
    }
    if (this.daysOfWeek != null &&
        !this.daysOfWeek!.every((day) => day >= 1 && day <= 7)) {
      throw ArgumentError(
        'Days of week must be between 1 (Monday) and 7 (Sunday)',
      );
    }
  }

  final RecurrenceFrequency frequency;
  final int interval;
  final List<int>? daysOfWeek;
  final DateTime? endDate;
  final int? occurrenceCount;

  static const _unset = Object();

  RecurrenceRule copyWith({
    RecurrenceFrequency? frequency,
    int? interval,
    Object? daysOfWeek = _unset,
    Object? endDate = _unset,
    Object? occurrenceCount = _unset,
  }) {
    return RecurrenceRule(
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      daysOfWeek: identical(daysOfWeek, _unset)
          ? this.daysOfWeek
          : daysOfWeek as List<int>?,
      endDate: identical(endDate, _unset) ? this.endDate : endDate as DateTime?,
      occurrenceCount: identical(occurrenceCount, _unset)
          ? this.occurrenceCount
          : occurrenceCount as int?,
    );
  }

  @override
  List<Object?> get props => [
    frequency,
    interval,
    daysOfWeek,
    endDate,
    occurrenceCount,
  ];

  @override
  String toString() =>
      'RecurrenceRule($frequency, interval: $interval, endDate: $endDate, count: $occurrenceCount)';
}
