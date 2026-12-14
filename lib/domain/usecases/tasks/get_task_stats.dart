import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/domain/entities/task_stats.dart';

final class GetTaskStats {
  const GetTaskStats();

  /// Counts one-off tasks only. Recurring tasks are counted per occurrence by
  /// [forInstances].
  TaskStats call(List<Task> tasks, DateTime now) {
    final counted = tasks
        .where((task) => !task.isDeleted && !task.isRecurring)
        .toList();
    return TaskStats(
      total: counted.length,
      done: counted.where((task) => task.isDone).length,
      overdue: counted.where((task) => task.isOverdue(now)).length,
    );
  }

  TaskStats forInstances(List<TaskInstance> instances, DateTime now) {
    final counted = instances.where((i) => !i.task.isDeleted).toList();
    return TaskStats(
      total: counted.length,
      done: counted.where((i) => i.isDone).length,
      overdue: counted.where((i) => i.isOverdue(now)).length,
    );
  }
}
