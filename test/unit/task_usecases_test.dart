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
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';
import 'package:tasky/domain/usecases/notifications/reschedule_all_reminders.dart';
import 'package:tasky/domain/usecases/tasks/complete_task_occurrence.dart';
import 'package:tasky/domain/usecases/tasks/get_task_instances.dart';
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
  Future<Result<List<Task>>> getTasks(String userId) async =>
      Ok(tasks.where((t) => t.userId == userId).toList());

  @override
  Stream<Result<List<Task>>> watchTasks(String userId) =>
      Stream.value(Ok(tasks.where((t) => t.userId == userId).toList()));

  @override
  Future<Result<Task?>> getTaskById(String id, String userId) async {
    final match = tasks
        .where((t) => t.id == id && t.userId == userId)
        .firstOrNull;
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
    final index = tasks.indexWhere(
      (t) => t.id == task.id && t.userId == task.userId,
    );
    if (index >= 0) {
      tasks[index] = task;
      return const Ok(null);
    }
    return Err(NotFoundFailure(task.id));
  }

  @override
  Future<Result<void>> deleteTask(
    String id,
    String userId,
    DateTime deletedAt,
  ) async {
    final index = tasks.indexWhere((t) => t.id == id && t.userId == userId);
    if (index >= 0) {
      tasks[index] = tasks[index].markDeleted(deletedAt);
      return const Ok(null);
    }
    return Err(NotFoundFailure(id));
  }

  @override
  Future<Result<void>> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  ) async {
    final index = tasks.indexWhere((t) => t.id == id && t.userId == userId);
    if (index >= 0) {
      tasks[index] = tasks[index].markRestored(restoredAt);
      return const Ok(null);
    }
    return Err(NotFoundFailure(id));
  }

  @override
  Future<Result<List<TaskOccurrence>>> getOccurrences(
    String parentTaskId,
    String userId,
  ) async {
    final matches = occurrences
        .where((o) => o.parentTaskId == parentTaskId && o.userId == userId)
        .toList();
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
  Future<Result<List<TaskOccurrence>>> getUserOccurrences(
    String userId,
  ) async => Ok(occurrences.where((o) => o.userId == userId).toList());
}

class FakeNotificationRepository implements NotificationRepository {
  @override
  Stream<String> get notificationTaskIds => const Stream<String>.empty();
  final scheduled = <String, DateTime>{};
  List<ReminderPlan> pendingPlans = [];
  final cancelled = <String>[];
  Result<void> scheduleResult = const Ok(null);
  Result<void> cancelResult = const Ok(null);

  @override
  Future<Result<bool>> requestPermission() async => const Ok(true);

  @override
  Future<Result<bool>> areNotificationsAllowed() async => const Ok(true);

  @override
  Future<Result<void>> cancelReminder(String taskId) async {
    cancelled.add(taskId);
    return cancelResult;
  }

  @override
  Future<Result<void>> rescheduleAllReminders(List<ReminderPlan> plans) async {
    pendingPlans = scheduleResult.isOk ? List.of(plans) : [];
    scheduled
      ..clear()
      ..addEntries(pendingPlans.map((plan) => MapEntry(plan.task.id, plan.at)));
    return scheduleResult;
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
    const userId = 'user_1';

    test('FilterAndSortTasks filters and sorts by newest by default', () {
      const filterSort = FilterAndSortTasks();
      final tasks = [
        Task(
          id: '1',
          userId: userId,
          title: 'Apple',
          createdAt: now.subtract(const Duration(hours: 1)),
          updatedAt: now,
          isImportant: false,
        ),
        Task(
          id: '2',
          userId: userId,
          title: 'Banana',
          createdAt: now,
          updatedAt: now,
          isImportant: true,
        ),
      ];

      final filtered = filterSort(tasks, const TaskQuery(searchText: 'ap'));
      expect(filtered.length, 1);
      expect(filtered.first.id, '1');

      final sortedByNewest = filterSort(tasks, const TaskQuery());
      expect(sortedByNewest.length, 2);
      expect(sortedByNewest.first.id, '2');
    });

    test('GetTaskStats calculates correctly', () {
      const getStats = GetTaskStats();
      final tasks = [
        Task(
          id: '1',
          userId: userId,
          title: 'Task 1',
          createdAt: now,
          updatedAt: now,
          completedAt: now,
        ),
        Task(
          id: '2',
          userId: userId,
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
        Task(
          id: '1',
          userId: userId,
          title: 'No Date',
          createdAt: now,
          updatedAt: now,
        ),
        Task(
          id: '2',
          userId: userId,
          title: 'Today',
          createdAt: now,
          updatedAt: now,
          dueDate: now,
        ),
        Task(
          id: '3',
          userId: userId,
          title: 'Overdue',
          createdAt: now,
          updatedAt: now,
          dueDate: now.subtract(const Duration(days: 2)),
        ),
        Task(
          id: '4',
          userId: userId,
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

    test('AddTask adds task successfully with explicit userId', () async {
      final repo = FakeTasksRepository();
      final addTask = AddTask(
        repository: repo,
        idGenerator: FakeIdGenerator(),
        clock: () => now,
      );

      final result = await addTask(title: 'New Task', userId: userId);
      expect(result.isOk, true);
      expect(repo.tasks.length, 1);
      expect(repo.tasks.first.title, 'New Task');
      expect(repo.tasks.first.userId, userId);
    });

    test('UpdateTask updates task successfully', () async {
      final repo = FakeTasksRepository();
      final task = Task(
        id: '1',
        userId: userId,
        title: 'Old',
        createdAt: now,
        updatedAt: now,
      );
      repo.tasks.add(task);

      final updateTask = UpdateTask(repository: repo, clock: () => now);
      final result = await updateTask(task.copyWith(title: 'Updated'));
      expect(result.isOk, true);
      expect(repo.tasks.first.title, 'Updated');
    });

    test('ToggleTaskDone toggles status successfully', () async {
      final repo = FakeTasksRepository();
      final task = Task(
        id: '1',
        userId: userId,
        title: 'Task',
        createdAt: now,
        updatedAt: now,
      );
      repo.tasks.add(task);

      final toggle = ToggleTaskDone(repository: repo, clock: () => now);
      final result = await toggle(task);
      expect(result.isOk, true);
      expect(result.valueOrNull?.isDone, true);
    });

    test('DeleteTask soft-deletes task owned by userId', () async {
      final repo = FakeTasksRepository();
      final task = Task(
        id: '1',
        userId: userId,
        title: 'Task',
        createdAt: now,
        updatedAt: now,
      );
      repo.tasks.add(task);

      final deleteTask = DeleteTask(repo, clock: () => now);
      final result = await deleteTask('1', userId);

      expect(result.isOk, true);
      expect(repo.tasks.first.isDeleted, true);
    });

    test('RestoreTask restores soft-deleted task', () async {
      final repo = FakeTasksRepository();
      final task = Task(
        id: '1',
        userId: userId,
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
    const userId = 'user_1';

    test(
      'preserves Jan 31 day of month across Feb (28th) returning to Mar 31',
      () {
        const generator = GenerateTaskOccurrences();
        final jan31 = DateTime(2025, 1, 31, 14, 30);
        final task = Task(
          id: '1',
          userId: userId,
          title: 'Monthly Task',
          createdAt: jan31,
          updatedAt: jan31,
          dueDate: jan31,
          hasDueTime: true,
          recurrenceRule: RecurrenceRule(
            frequency: RecurrenceFrequency.monthly,
          ),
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
      },
    );

    test('weekly recurrence respects selected daysOfWeek and interval', () {
      const generator = GenerateTaskOccurrences();
      final monday = DateTime(2025, 1, 6);
      final task = Task(
        id: '1',
        userId: userId,
        title: 'Mon & Wed Task',
        createdAt: monday,
        updatedAt: monday,
        dueDate: monday,
        recurrenceRule: RecurrenceRule(
          frequency: RecurrenceFrequency.weekly,
          interval: 1,
          daysOfWeek: const [1, 3],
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

    test(
      'RecurrenceRule enforces daysOfWeek unmodifiability and value checks',
      () {
        final days = [1, 3, 5];
        final rule = RecurrenceRule(
          frequency: RecurrenceFrequency.weekly,
          daysOfWeek: days,
        );

        expect(() => (rule.daysOfWeek as List).add(7), throwsUnsupportedError);
        expect(
          () => RecurrenceRule(
            frequency: RecurrenceFrequency.weekly,
            daysOfWeek: const [8],
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('Recurring tasks', () {
    const userId = 'user_1';
    final created = DateTime(2025, 1, 1);

    Task daily({DateTime? dueDate, bool hasDueTime = true, String id = 'r1'}) =>
        Task(
          id: id,
          userId: userId,
          title: 'Daily',
          createdAt: created,
          updatedAt: created,
          dueDate: dueDate ?? DateTime(2025, 1, 10, 9, 0),
          hasDueTime: hasDueTime,
          recurrenceRule: RecurrenceRule(frequency: RecurrenceFrequency.daily),
        );

    test('daily recurrence keeps the same wall-clock time across DST', () {
      const generator = GenerateTaskOccurrences();
      final task = daily(dueDate: DateTime(2025, 3, 28, 9, 0));
      final dates = generator(
        task: task,
        startDate: DateTime(2025, 3, 28),
        endDate: DateTime(2025, 4, 3),
      );
      expect(dates.length, 7);
      for (final d in dates) {
        expect(d.hour, 9);
        expect(d.minute, 0);
      }
    });

    test(
      'missed recurring occurrences older than 14 days remain available',
      () {
        final task = daily(dueDate: DateTime(2025, 1, 1, 9));
        final instances = GetTaskInstances(
          repository: FakeTasksRepository(),
        ).build([task], const [], from: DateTime(1), to: DateTime(2025, 1, 20));

        expect(instances, hasLength(20));
        expect(instances.first.date, DateTime(2025, 1, 1, 9));
        expect(instances.last.date, DateTime(2025, 1, 20, 9));
      },
    );

    test('AddTask rejects a recurring task without a due date', () async {
      final repo = FakeTasksRepository();
      final add = AddTask(
        repository: repo,
        idGenerator: FakeIdGenerator(),
        clock: () => created,
      );
      final result = await add(
        title: 'No date',
        userId: userId,
        recurrenceRule: RecurrenceRule(frequency: RecurrenceFrequency.daily),
      );
      expect(result.isErr, true);
      expect(
        (result.failureOrNull! as ValidationFailure).error,
        ValidationError.recurrenceRequiresDueDate,
      );
      expect(repo.tasks, isEmpty);
    });

    test('recurring parent is not overdue and not counted in stats', () {
      final task = daily(dueDate: DateTime(2025, 1, 1, 9, 0));
      expect(task.isOverdue(DateTime(2025, 2, 1)), false);
      final stats = const GetTaskStats()([task], DateTime(2025, 2, 1));
      expect(stats.total, 0);
    });

    test('GetTaskInstances gives every occurrence its own status', () {
      final task = daily(dueDate: DateTime(2025, 1, 10, 9, 0));
      final done = TaskOccurrence(
        id: 'o1',
        parentTaskId: task.id,
        userId: userId,
        occurrenceDate: DateTime(2025, 1, 11),
        updatedAt: created,
        completedAt: created,
      );
      final instances = GetTaskInstances(repository: FakeTasksRepository())
          .build(
            [task],
            [done],
            from: DateTime(2025, 1, 10),
            to: DateTime(2025, 1, 12),
          );
      expect(instances.length, 3);
      expect(instances.map((i) => i.isDone), [false, true, false]);
    });

    test(
      'CompleteTaskOccurrence rejects a date that is not an occurrence',
      () async {
        final repo = FakeTasksRepository()
          ..tasks = [
            Task(
              id: 'w1',
              userId: userId,
              title: 'Weekly',
              createdAt: created,
              updatedAt: created,
              dueDate: DateTime(2025, 1, 6, 9, 0), // Monday
              hasDueTime: true,
              recurrenceRule: RecurrenceRule(
                frequency: RecurrenceFrequency.weekly,
                daysOfWeek: const [1],
              ),
            ),
          ];
        final complete = CompleteTaskOccurrence(
          repository: repo,
          idGenerator: FakeIdGenerator(),
          clock: () => created,
        );
        final result = await complete(
          parentTaskId: 'w1',
          userId: userId,
          occurrenceDate: DateTime(2025, 1, 8), // Wednesday
          isDone: true,
        );
        expect(result.isErr, true);
        expect(repo.occurrences, isEmpty);
      },
    );

    test('RefreshTaskReminder skips completed occurrences', () async {
      final task = daily(dueDate: DateTime(2025, 1, 10, 9, 0));
      final repo = FakeTasksRepository()
        ..tasks = [task]
        ..occurrences = [
          TaskOccurrence(
            id: 'o1',
            parentTaskId: task.id,
            userId: userId,
            occurrenceDate: DateTime(2025, 1, 10),
            updatedAt: created,
            completedAt: created,
          ),
        ];
      final notifications = FakeNotificationRepository();
      final refresh = RefreshTaskReminder(
        tasksRepository: repo,
        notificationRepository: notifications,
        clock: () => DateTime(2025, 1, 10, 8, 0),
      );

      await refresh(task);

      expect(
        notifications.pendingPlans
            .where((plan) => plan.task.id == task.id)
            .first
            .at,
        DateTime(2025, 1, 11, 9, 0),
      );
    });

    test(
      'global reminder planning keeps only the 60 earliest reminders',
      () async {
        final now = DateTime(2025, 1, 10, 8);
        final tasks = List.generate(
          75,
          (index) => Task(
            id: 'global_$index',
            userId: userId,
            title: 'Reminder $index',
            createdAt: now,
            updatedAt: now,
            dueDate: now.add(Duration(minutes: index + 1)),
            hasDueTime: true,
          ),
        );
        final repository = FakeTasksRepository()..tasks.addAll(tasks);
        final notifications = FakeNotificationRepository();
        final refresh = RefreshTaskReminder(
          tasksRepository: repository,
          notificationRepository: notifications,
          clock: () => now,
        );

        final result = await RescheduleAllReminders(
          refreshTaskReminder: refresh,
        )(tasks);

        expect(result.isOk, isTrue);
        expect(notifications.pendingPlans, hasLength(60));
        expect(
          notifications.pendingPlans.map((plan) => plan.at),
          orderedEquals(
            List.generate(60, (index) => now.add(Duration(minutes: index + 1))),
          ),
        );
      },
    );

    test('one recurring task can use the full global queue', () async {
      final now = DateTime(2025, 1, 10, 8);
      final task = daily(
        id: 'single_recurring',
        dueDate: DateTime(2025, 1, 10, 9),
      );
      final repository = FakeTasksRepository()..tasks.add(task);
      final notifications = FakeNotificationRepository();
      final refresh = RefreshTaskReminder(
        tasksRepository: repository,
        notificationRepository: notifications,
        clock: () => now,
      );

      await RescheduleAllReminders(refreshTaskReminder: refresh)([task]);

      expect(notifications.pendingPlans, hasLength(60));
      expect(notifications.pendingPlans.first.at, DateTime(2025, 1, 10, 9));
    });

    test('recurring reminders compete within the same global limit', () async {
      final now = DateTime(2025, 1, 10, 8);
      final tasks = List.generate(
        10,
        (index) => daily(
          id: 'recurring_$index',
          dueDate: DateTime(2025, 1, 10, 9 + index % 2),
        ),
      );
      final repository = FakeTasksRepository()..tasks.addAll(tasks);
      final notifications = FakeNotificationRepository();
      final refresh = RefreshTaskReminder(
        tasksRepository: repository,
        notificationRepository: notifications,
        clock: () => now,
      );

      await RescheduleAllReminders(refreshTaskReminder: refresh)(tasks);

      expect(notifications.pendingPlans, hasLength(60));
      final times = notifications.pendingPlans.map((plan) => plan.at).toList();
      expect(times, orderedEquals(times.toList()..sort()));
      expect(
        notifications.pendingPlans.map((plan) => plan.task.id).toSet(),
        hasLength(10),
      );

      final firstQueue = notifications.pendingPlans
          .map((plan) => '${plan.task.id}@${plan.at.toIso8601String()}')
          .toSet();

      await RescheduleAllReminders(refreshTaskReminder: refresh)(tasks);
      expect(notifications.pendingPlans, hasLength(60));
      expect(
        notifications.pendingPlans
            .map((plan) => '${plan.task.id}@${plan.at.toIso8601String()}')
            .toSet(),
        firstQueue,
      );
    });

    test(
      'deleting a task rebuilds the global queue and includes the next eligible reminder',
      () async {
        final now = DateTime(2025, 1, 10, 8);
        final tasks = List.generate(
          61,
          (index) => Task(
            id: 'task_$index',
            userId: userId,
            title: 'Task $index',
            createdAt: now,
            updatedAt: now,
            dueDate: now.add(Duration(minutes: index + 1)),
            hasDueTime: true,
          ),
        );
        final repository = FakeTasksRepository()..tasks.addAll(tasks);
        final notifications = FakeNotificationRepository();
        final refresh = RefreshTaskReminder(
          tasksRepository: repository,
          notificationRepository: notifications,
          clock: () => now,
        );
        final delete = DeleteTask(
          repository,
          clock: () => now,
          refreshReminder: refresh,
        );

        await RescheduleAllReminders(refreshTaskReminder: refresh)(tasks);
        expect(notifications.pendingPlans, hasLength(60));
        expect(
          notifications.pendingPlans.any((p) => p.task.id == 'task_0'),
          isTrue,
        );
        expect(
          notifications.pendingPlans.any((p) => p.task.id == 'task_60'),
          isFalse,
        );

        final result = await delete('task_0', userId);
        expect(result.isOk, isTrue);
        expect(
          notifications.pendingPlans.any((p) => p.task.id == 'task_60'),
          isTrue,
        );
      },
    );

    test('recurring reminders do not exceed the recurrence end date', () async {
      final task = Task(
        id: 'ends_soon',
        userId: userId,
        title: 'Ending series',
        createdAt: created,
        updatedAt: created,
        dueDate: DateTime(2025, 1, 10, 9),
        hasDueTime: true,
        recurrenceRule: RecurrenceRule(
          frequency: RecurrenceFrequency.daily,
          endDate: DateTime(2025, 1, 11),
        ),
      );
      final repository = FakeTasksRepository()..tasks.add(task);
      final refresh = RefreshTaskReminder(
        tasksRepository: repository,
        notificationRepository: FakeNotificationRepository(),
        clock: () => DateTime(2025, 1, 10, 8),
      );

      expect(await refresh.upcomingReminderTimes(task), [
        DateTime(2025, 1, 10, 9),
        DateTime(2025, 1, 11, 9),
      ]);
    });

    test('completed and deleted tasks do not receive reminders', () async {
      final now = DateTime(2025, 1, 10, 8);
      final completed = Task(
        id: 'completed_reminder',
        userId: userId,
        title: 'Completed',
        createdAt: now,
        updatedAt: now,
        dueDate: now.add(const Duration(hours: 1)),
        hasDueTime: true,
        completedAt: now,
      );
      final deleted = Task(
        id: 'deleted_reminder',
        userId: userId,
        title: 'Deleted',
        createdAt: now,
        updatedAt: now,
        dueDate: now.add(const Duration(hours: 2)),
        hasDueTime: true,
        isDeleted: true,
      );
      final repository = FakeTasksRepository()
        ..tasks.addAll([completed, deleted]);
      final notifications = FakeNotificationRepository();
      final refresh = RefreshTaskReminder(
        tasksRepository: repository,
        notificationRepository: notifications,
        clock: () => now,
      );

      await RescheduleAllReminders(refreshTaskReminder: refresh)([
        completed,
        deleted,
      ]);

      expect(notifications.pendingPlans, isEmpty);
    });

    test('reminder scheduling failure does not fail a saved task', () async {
      final fakeNow = DateTime(2025, 1, 10, 12, 0);
      final repository = FakeTasksRepository();
      final notifications = FakeNotificationRepository()
        ..scheduleResult = const Err(StorageFailure());
      final refresh = RefreshTaskReminder(
        tasksRepository: repository,
        notificationRepository: notifications,
        clock: () => fakeNow,
      );
      final add = AddTask(
        repository: repository,
        idGenerator: FakeIdGenerator(),
        clock: () => fakeNow,
        refreshReminder: refresh,
      );

      final result = await add(
        title: 'Reminder task',
        userId: userId,
        dueDate: fakeNow.add(const Duration(minutes: 5)),
        hasDueTime: true,
      );

      expect(result.isOk, isTrue);
      expect(repository.tasks, hasLength(1));
      expect(notifications.scheduled, isEmpty);
    });

    test('updating a reminder replaces its previous scheduled time', () async {
      final fakeNow = DateTime(2025, 1, 10, 12, 0);
      final original = Task(
        id: 'reminder_update',
        userId: userId,
        title: 'Reminder task',
        createdAt: fakeNow,
        updatedAt: fakeNow,
        dueDate: fakeNow.add(const Duration(minutes: 5)),
        hasDueTime: true,
      );
      final repository = FakeTasksRepository()..tasks.add(original);
      final notifications = FakeNotificationRepository()
        ..scheduled[original.id] = original.dueDate!;
      final refresh = RefreshTaskReminder(
        tasksRepository: repository,
        notificationRepository: notifications,
        clock: () => fakeNow,
      );
      final update = UpdateTask(
        repository: repository,
        clock: () => fakeNow,
        refreshReminder: refresh,
      );
      final changedTime = fakeNow.add(const Duration(minutes: 10));

      final result = await update(original.copyWith(dueDate: changedTime));

      expect(result.isOk, isTrue);
      expect(notifications.scheduled[original.id], changedTime);
    });

    test(
      'RefreshTaskReminder cancels when a one-off task is in the past',
      () async {
        final task = Task(
          id: 't1',
          userId: userId,
          title: 'Past',
          createdAt: created,
          updatedAt: created,
          dueDate: DateTime(2025, 1, 2, 9, 0),
          hasDueTime: true,
        );
        final notifications = FakeNotificationRepository();
        final repository = FakeTasksRepository()..tasks.add(task);
        final refresh = RefreshTaskReminder(
          tasksRepository: repository,
          notificationRepository: notifications,
          clock: () => DateTime(2025, 1, 3),
        );

        await refresh(task);

        expect(notifications.scheduled, isEmpty);
        expect(notifications.pendingPlans, isEmpty);
      },
    );
  });
}
