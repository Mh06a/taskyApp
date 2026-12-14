import 'package:tasky/core/enums/task_sort.dart';
import 'package:tasky/core/enums/task_status_filter.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/domain/entities/task_query.dart';

final class FilterAndSortTasks {
  const FilterAndSortTasks();

  List<Task> call(List<Task> tasks, TaskQuery query) {
    final search = query.searchText.trim().toLowerCase();

    final result = tasks
        .where((task) => _matches(task, task.isDone, query, search))
        .toList();

    result.sort(_comparatorFor(query.sort));
    return result;
  }

  /// Same filtering and sorting for instances. "Done" is the state of the
  /// instance itself, so each occurrence of a recurring task counts on its own.
  List<TaskInstance> forInstances(
    List<TaskInstance> instances,
    TaskQuery query,
  ) {
    final search = query.searchText.trim().toLowerCase();

    final result = instances
        .where((i) => _matches(i.task, i.isDone, query, search))
        .toList();

    result.sort(_instanceComparatorFor(query.sort));
    return result;
  }

  bool _matches(Task task, bool isDone, TaskQuery query, String search) {
    if (task.isDeleted) return false;

    final statusMatches = switch (query.status) {
      TaskStatusFilter.all => true,
      TaskStatusFilter.todo => !isDone,
      TaskStatusFilter.done => isDone,
    };
    if (!statusMatches) return false;

    if (query.onlyImportant && !task.isImportant) return false;

    if (search.isEmpty) return true;
    return task.title.toLowerCase().contains(search) ||
        task.description.toLowerCase().contains(search);
  }

  Comparator<Task> _comparatorFor(TaskSort sort) {
    return switch (sort) {
      TaskSort.newest => _byNewest,
      TaskSort.dueDate => _byDueDate,
      TaskSort.important => _byImportant,
    };
  }

  Comparator<TaskInstance> _instanceComparatorFor(TaskSort sort) {
    return switch (sort) {
      TaskSort.newest => _instanceByNewest,
      TaskSort.dueDate => _instanceByDueDate,
      TaskSort.important => _instanceByImportant,
    };
  }

  int _byNewest(Task a, Task b) {
    final byDate = b.createdAt.compareTo(a.createdAt);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }

  int _byDueDate(Task a, Task b) {
    final byDue = _compareDue(a.dueDate, a.hasDueTime, b.dueDate, b.hasDueTime);
    return byDue != 0 ? byDue : _byNewest(a, b);
  }

  int _byImportant(Task a, Task b) {
    if (a.isImportant != b.isImportant) {
      return a.isImportant ? -1 : 1;
    }
    return _byNewest(a, b);
  }

  int _instanceByNewest(TaskInstance a, TaskInstance b) {
    final byTask = _byNewest(a.task, b.task);
    if (byTask != 0) return byTask;
    return _compareDue(a.date, a.task.hasDueTime, b.date, b.task.hasDueTime);
  }

  int _instanceByDueDate(TaskInstance a, TaskInstance b) {
    final byDue = _compareDue(
      a.date,
      a.task.hasDueTime,
      b.date,
      b.task.hasDueTime,
    );
    return byDue != 0 ? byDue : _instanceByNewest(a, b);
  }

  int _instanceByImportant(TaskInstance a, TaskInstance b) {
    if (a.task.isImportant != b.task.isImportant) {
      return a.task.isImportant ? -1 : 1;
    }
    return _instanceByNewest(a, b);
  }

  /// Dated items first, earliest day first; on the same day, items with a time
  /// are ordered by that time. Returns 0 when nothing separates the two.
  int _compareDue(DateTime? dueA, bool timeA, DateTime? dueB, bool timeB) {
    if (dueA == null && dueB == null) return 0;
    if (dueA == null) return 1;
    if (dueB == null) return -1;

    final byDay = dueA.dateOnly.compareTo(dueB.dateOnly);
    if (byDay != 0) return byDay;
    if (timeA && timeB) return dueA.compareTo(dueB);
    return 0;
  }
}
