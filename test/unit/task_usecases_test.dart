import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/enums/due_group.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/entities/task_query.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/tasks/add_task.dart';
import 'package:tasky/domain/usecases/tasks/delete_task.dart';
import 'package:tasky/domain/usecases/tasks/filter_and_sort_tasks.dart';
import 'package:tasky/domain/usecases/tasks/generate_task_occurrences.dart';
import 'package:tasky/domain/usecases/tasks/get_task_stats.dart';
import 'package:tasky/domain/usecases/tasks/group_tasks_by_due_date.dart';
import 'package:tasky/domain/usecases/tasks/restore_task.dart';
import 'package:tasky/domain/usecases/tasks/toggle_task_done.dart';
import 'package:tasky/domain/usecases/tasks/update_task.dart';

class FakeTasksRepository implements TasksRepository {
  List<Task> tasks = [];
  List<TaskOccurrence> occurrences = [];
  bool shouldFail = false;

  @override
  Future<Result<List<Task>>> getTasks(String userId) async => Ok(tasks);

  @override
  Stream<Result<List<Task>>> watchTasks(String userId) =>
      Stream.value(Ok(tasks));

  @override
  Future<Result<Task?>> getTaskById(String id) async {
    final match = tasks.where((t) => t.id == id).firstOrNull;
    return Ok(match);
  }

  @override
  Future<Result<void>> addTask(Task task) async {
    if (shouldFail) return Err(StorageFailure());
    tasks.add(task);
    return const Ok(null);
  }

  @override
  Future<Result<void>> updateTask(Task task) async {
    if (shouldFail) return Err(StorageFailure());
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      tasks[index] = task;
      return const Ok(null);
    }
    return Err(NotFoundFailure(task.id));
  }

  @override
  Future<Result<void>> deleteTask(String id, DateTime deletedAt) async {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index >= 0) {
      tasks[index] = tasks[index].markDeleted(deletedAt);
      return const Ok(null);
    }
    return Err(NotFoundFailure(id));
  }

  @override
  Future<Result<void>> restoreTask(String id, DateTime restoredAt) async {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index >= 0) {
      tasks[index] = tasks[index].markRestored(restoredAt);
      return const Ok(null);
    }
    return Err(NotFoundFailure(id));
  }

  @override
  Future<Result<void>> deleteAllTasks(String userId) async {
    tasks.clear();
    return const Ok(null);
  }

  @override
  Future<Result<List<TaskOccurrence>>> getOccurrences(
      String parentTaskId) async {
    final matches =
        occurrences.where((o) => o.parentTaskId == parentTaskId).toList();
    return Ok(matches);
  }

  @override
  Future<Result<void>> saveOccurrence(TaskOccurrence occurrence) async {
    final index = occurrences.indexWhere((o) => o.id == occurrence.id);
    if (index >= 0) {
      occurrences[index] = occurrence;
    } else {
      occurrences.add(occurrence);
    }
    return const Ok(null);
  }

  @override
  Future<Result<void>> deleteOccurrence(String id) async {
    occurrences.removeWhere((o) => o.id == id);
    return const Ok(null);
  }

  @override
  Future<Result<List<Task>>> getPendingSyncTasks(String userId) async =>
      Ok(tasks.where((t) => !t.isDeleted).toList());

  @override
  Future<Result<void>> upsertTasks(List<Task> newTasks) async {
    for (final task in newTasks) {
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index >= 0) {
        tasks[index] = task;
      } else {
        tasks.add(task);
      }
    }
    return const Ok(null);
  }
}

class FakeIdGenerator implements IdGenerator {
  int _counter = 0;
  @override
  String generate() => 'id_${++_counter}';
}

void main() {
  group('Task Usecases & Helpers', () {
    final now = DateTime(2025, 1, 10, 12, 0);

    test('FilterAndSortTasks filters and sorts correctly', () {
      const filterSort = FilterAndSortTasks();
      final tasks = [
        Task(
          id: '1',
          title: 'Apple',
          createdAt: now.subtract(const Duration(hours: 1)),
          updatedAt: now,
          isImportant: false,
        ),
        Task(
          id: '2',
          title: 'Banana',
          createdAt: now,
          updatedAt: now,
          isImportant: true,
        ),
      ];

      final filtered = filterSort(tasks, const TaskQuery(searchText: 'ap'));
      expect(filtered.length, 1);
      expect(filtered.first.id, '1');

      final sortedByImportant =
          filterSort(tasks, const TaskQuery(onlyImportant: true));
      expect(sortedByImportant.length, 1);
      expect(sortedByImportant.first.id, '2');
    });

    test('GetTaskStats calculates correctly', () {
      const getStats = GetTaskStats();
      final tasks = [
        Task(
          id: '1',
          title: 'Task 1',
          createdAt: now,
          updatedAt: now,
          completedAt: now,
        ),
        Task(
          id: '2',
          title: 'Task 2',
          createdAt: now,
          updatedAt: now,
          dueDate: now.subtract(const Duration(days: 1)),
        ),
      ];

      final stats = getStats(tasks, now);
      expect(stats.total, 2);
      expect(stats.done, 1);
      expect(stats.overdue, 1);
    });

    test('GroupTasksByDueDate groups correctly', () {
      const groupTasks = GroupTasksByDueDate();
      final tasks = [
        Task(id: '1', title: 'No Date', createdAt: now, updatedAt: now),
        Task(
          id: '2',
          title: 'Today',
          createdAt: now,
          updatedAt: now,
          dueDate: now,
        ),
        Task(
          id: '3',
          title: 'Overdue',
          createdAt: now,
          updatedAt: now,
          dueDate: now.subtract(const Duration(days: 2)),
        ),
        Task(
          id: '4',
          title: 'Later',
          createdAt: now,
          updatedAt: now,
          dueDate: now.add(const Duration(days: 2)),
        ),
      ];

      final groups = groupTasks(tasks, now);
      expect(groups[DueGroup.noDate]?.length, 1);
      expect(groups[DueGroup.today]?.length, 1);
      expect(groups[DueGroup.overdue]?.length, 1);
      expect(groups[DueGroup.later]?.length, 1);
    });

    test('AddTask adds task successfully', () async {
      final repo = FakeTasksRepository();
      final addTask = AddTask(
        repository: repo,
        idGenerator: FakeIdGenerator(),
        clock: () => now,
      );

      final result = await addTask(title: 'New Task');
      expect(result.isOk, true);
      expect(repo.tasks.length, 1);
      expect(repo.tasks.first.title, 'New Task');
    });

    test('UpdateTask updates task successfully', () async {
      final repo = FakeTasksRepository();
      final task = Task(id: '1', title: 'Old', createdAt: now, updatedAt: now);
      repo.tasks.add(task);

      final updateTask = UpdateTask(repository: repo, clock: () => now);
      final result = await updateTask(task.copyWith(title: 'Updated'));
      expect(result.isOk, true);
      expect(repo.tasks.first.title, 'Updated');
    });

    test('ToggleTaskDone toggles status successfully', () async {
      final repo = FakeTasksRepository();
      final task = Task(id: '1', title: 'Task', createdAt: now, updatedAt: now);
      repo.tasks.add(task);

      final toggle = ToggleTaskDone(repository: repo, clock: () => now);
      final result = await toggle(task);
      expect(result.isOk, true);
      expect(result.valueOrNull?.isDone, true);
    });

    test('DeleteTask soft-deletes task', () async {
      final repo = FakeTasksRepository();
      final task = Task(id: '1', title: 'Task', createdAt: now, updatedAt: now);
      repo.tasks.add(task);

      final deleteTask = DeleteTask(repo, clock: () => now);
      final result = await deleteTask('1');

      expect(result.isOk, true);
      expect(repo.tasks.first.isDeleted, true);
    });

    test('RestoreTask restores soft-deleted task', () async {
      final repo = FakeTasksRepository();
      final task = Task(
        id: '1',
        title: 'Task',
        createdAt: now,
        updatedAt: now,
        isDeleted: true,
        deletedAt: now,
      );
      repo.tasks.add(task);

      final restoreTask = RestoreTask(repo, clock: () => now);
      final result = await restoreTask(task);

      expect(result.isOk, true);
      expect(repo.tasks.first.isDeleted, false);
    });
  });

  group('GenerateTaskOccurrences', () {
    test('preserves Jan 31 day of month across Feb (28th) returning to Mar 31', () {
      const generator = GenerateTaskOccurrences();
      final jan31 = DateTime(2025, 1, 31, 14, 30);
      final task = Task(
        id: '1',
        title: 'Monthly Task',
        createdAt: jan31,
        updatedAt: jan31,
        dueDate: jan31,
        hasDueTime: true,
        recurrenceRule: RecurrenceRule(frequency: RecurrenceFrequency.monthly),
      );

      final dates = generator(
        task: task,
        startDate: DateTime(2025, 1, 1),
        endDate: DateTime(2025, 4, 1),
      );

      expect(dates.length, 3);
      expect(dates[0], DateTime(2025, 1, 31, 14, 30));
      expect(dates[1], DateTime(2025, 2, 28, 14, 30));
      expect(dates[2], DateTime(2025, 3, 31, 14, 30));
    });

    test('weekly recurrence respects selected daysOfWeek and interval', () {
      const generator = GenerateTaskOccurrences();
      final monday = DateTime(2025, 1, 6); // Jan 6, 2025 is Monday
      final task = Task(
        id: '1',
        title: 'Mon & Wed Task',
        createdAt: monday,
        updatedAt: monday,
        dueDate: monday,
        recurrenceRule: RecurrenceRule(
          frequency: RecurrenceFrequency.weekly,
          interval: 1,
          daysOfWeek: const [1, 3], // Mon & Wed
        ),
      );

      final dates = generator(
        task: task,
        startDate: DateTime(2025, 1, 1),
        endDate: DateTime(2025, 1, 20),
      );

      expect(dates.length, 5);
      expect(dates[0].weekday, DateTime.monday);
      expect(dates[1].weekday, DateTime.wednesday);
      expect(dates[2].weekday, DateTime.monday);
      expect(dates[3].weekday, DateTime.wednesday);
      expect(dates[4].weekday, DateTime.monday);
    });

    test('RecurrenceRule enforces daysOfWeek unmodifiability and value checks', () {
      final days = [1, 3, 5];
      final rule = RecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        daysOfWeek: days,
      );

      expect(() => (rule.daysOfWeek as List).add(7), throwsUnsupportedError);
      expect(() => RecurrenceRule(frequency: RecurrenceFrequency.weekly, daysOfWeek: const [8]), throwsAssertionError);
    });
  });
}
