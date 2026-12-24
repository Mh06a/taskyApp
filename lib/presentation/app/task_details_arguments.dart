/// Identifies what the task details screen should show: a task, and for a
/// recurring task the day of the occurrence that was opened.
class TaskDetailsArguments {
  const TaskDetailsArguments({required this.taskId, this.date});

  final String taskId;
  final DateTime? date;
}
