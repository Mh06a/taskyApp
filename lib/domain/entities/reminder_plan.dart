import 'package:equatable/equatable.dart';
import 'package:tasky/domain/entities/task.dart';

/// One planned notification: remind about [task] at [at].
class ReminderPlan extends Equatable {
  const ReminderPlan({required this.task, required this.at});

  final Task task;
  final DateTime at;

  @override
  List<Object?> get props => [task, at];
}
