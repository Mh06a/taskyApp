import 'package:tasky/domain/entities/recurrence_rule.dart';

/// Arguments of the repeat schedule route.
class RepeatScheduleArguments {
  const RepeatScheduleArguments({required this.dueDate, this.rule});

  final DateTime dueDate;
  final RecurrenceRule? rule;
}
