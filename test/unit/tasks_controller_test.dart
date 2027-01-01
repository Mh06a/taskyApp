import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/enums/async_status.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/core/enums/task_sort.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/auth_result.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/usecases/auth/get_current_user.dart';
import 'package:tasky/domain/usecases/tasks/add_task.dart';
import 'package:tasky/domain/usecases/tasks/complete_task_occurrence.dart';
import 'package:tasky/domain/usecases/tasks/delete_task.dart';
import 'package:tasky/domain/usecases/tasks/filter_and_sort_tasks.dart';
import 'package:tasky/domain/usecases/tasks/get_task_instances.dart';
import 'package:tasky/domain/usecases/tasks/get_task_stats.dart';
import 'package:tasky/domain/usecases/tasks/group_tasks_by_due_date.dart';
import 'package:tasky/domain/usecases/tasks/restore_task.dart';
import 'package:tasky/domain/usecases/tasks/toggle_task_done.dart';
import 'package:tasky/domain/usecases/tasks/update_task.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';

class _FakeTasksRepository implements TasksRepository {
  final List<Task> tasks = [];
  final List<TaskOccurrence> occurrences = [];
  Future<Result<void>> Function(Task)? onAdd;
  bool failLoad = false;

  @override
  Future<Result<List<Task>>> getTasks(String userId) async => failLoad
      ? Err(StorageFailure())
      : Ok(
          tasks
              .where((task) => task.userId == userId && !task.isDeleted)
              .toList(),
        );

  @override
  Stream<Result<List<Task>>> watchTasks(String userId) => const Stream.empty();

  @override
  Future<Result<Task?>> getTaskById(String id, String userId) async => Ok(
    tasks.where((task) => task.id == id && task.userId == userId).firstOrNull,
  );

  @override
  Future<Result<void>> addTask(Task task) async {
    final result = await onAdd?.call(task) ?? const Ok(null);
    if (result.isOk) tasks.add(task);
    return result;
  }

  @override
  Future<Result<void>> updateTask(Task task) async {
    final index = tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return Err(NotFoundFailure(task.id));
    tasks[index] = task;
    return const Ok(null);
  }

  @override
  Future<Result<void>> deleteTask(
    String id,
    String userId,
    DateTime deletedAt,
  ) async => _replace(id, userId, (task) => task.markDeleted(deletedAt));

  @override
  Future<Result<void>> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  ) async => _replace(id, userId, (task) => task.markRestored(restoredAt));

  Result<void> _replace(String id, String userId, Task Function(Task) change) {
    final index = tasks.indexWhere(
      (task) => task.id == id && task.userId == userId,
    );
    if (index < 0) return Err(NotFoundFailure(id));
    tasks[index] = change(tasks[index]);
    return const Ok(null);
  }

  @override
  Future<Result<List<TaskOccurrence>>> getOccurrences(
    String parentTaskId,
    String userId,
  ) async => Ok(
    occurrences
        .where(
          (item) => item.parentTaskId == parentTaskId && item.userId == userId,
        )
        .toList(),
  );

  @override
  Future<Result<List<TaskOccurrence>>> getUserOccurrences(
    String userId,
  ) async => Ok(occurrences.where((item) => item.userId == userId).toList());

  @override
  Future<Result<void>> saveOccurrence(TaskOccurrence occurrence) async {
    occurrences.removeWhere(
      (item) =>
          item.parentTaskId == occurrence.parentTaskId &&
          item.occurrenceDate == occurrence.occurrenceDate,
    );
    occurrences.add(occurrence);
    return const Ok(null);
  }
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.user);
  final User user;

  @override
  Future<Result<User?>> getCurrentUser() async => Ok(user);
  @override
  Stream<Result<User?>> watchAuthState() => const Stream.empty();
  @override
  Future<Result<User>> signInAsGuest() async => Ok(user);
  @override
  Future<Result<AuthResult>> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) => throw UnimplementedError();
  @override
  Future<Result<AuthResult>> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) => throw UnimplementedError();
  @override
  Future<Result<AuthResult>> convertGuestToAccount({
    required String email,
    required String password,
  }) => throw UnimplementedError();
  @override
  Future<Result<void>> signOut({bool everywhere = false}) async =>
      const Ok(null);
  @override
  Future<Result<void>> requestPasswordReset(String email) async =>
      const Ok(null);
  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async => const Ok(null);
  @override
  Future<Result<void>> deleteAccount() async => const Ok(null);
}

class _FakeIdGenerator implements IdGenerator {
  int value = 0;
  @override
  String generate() => 'task_${++value}';
}

void main() {
  group('TasksController', () {
    late DateTime now;
    late _FakeTasksRepository repository;
    late TasksController controller;

    setUp(() {
      now = DateTime(2025, 1, 1);
      repository = _FakeTasksRepository();
      final user = User(id: 'guest', isGuest: true, createdAt: now);
      final authRepository = _FakeAuthRepository(user);
      controller = TasksController(
        getCurrentUser: GetCurrentUser(authRepository),
        getTaskInstances: GetTaskInstances(repository: repository),
        addTask: AddTask(
          repository: repository,
          idGenerator: _FakeIdGenerator(),
          clock: () => now,
        ),
        updateTask: UpdateTask(repository: repository, clock: () => now),
        deleteTask: DeleteTask(repository, clock: () => now),
        toggleTaskDone: ToggleTaskDone(
          repository: repository,
          clock: () => now,
        ),
        completeTaskOccurrence: CompleteTaskOccurrence(
          repository: repository,
          idGenerator: _FakeIdGenerator(),
          clock: () => now,
        ),
        restoreTask: RestoreTask(repository, clock: () => now),
        filterAndSortTasks: const FilterAndSortTasks(),
        groupTasksByDueDate: const GroupTasksByDueDate(),
        getTaskStats: const GetTaskStats(),
        clock: () => now,
      );
    });

    tearDown(() => controller.dispose());

    test('loads instances for the active guest', () async {
      repository.tasks.add(
        Task(
          id: 'one',
          userId: 'guest',
          title: 'Task',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await controller.loadTasks();
      expect(controller.loadStatus, AsyncStatus.success);
      expect(controller.instances.single.task.title, 'Task');
      expect(controller.activeUserId, 'guest');
    });

    test('reports load failure without losing the active user', () async {
      repository.failLoad = true;
      await controller.loadTasks();
      expect(controller.loadStatus, AsyncStatus.failure);
      expect(controller.activeUserId, 'guest');
      expect(controller.errorMessage, isNotNull);
    });

    test('does not notify listeners for unchanged filters', () {
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.search('');
      controller.changeSort(TaskSort.dueDate);
      controller.applyFilters(sort: TaskSort.dueDate, tab: TasksTab.all);
      controller.resetFilters();

      expect(notifications, 0);
    });

    test(
      'overdue filtering reflects time passing without data changes',
      () async {
        final dueAt = DateTime(2025, 1, 1, 12);
        repository.tasks.add(
          Task(
            id: 'timed',
            userId: 'guest',
            title: 'Timed task',
            dueDate: dueAt,
            hasDueTime: true,
            createdAt: now,
            updatedAt: now,
          ),
        );
        await controller.loadTasks();
        controller.changeTab(TasksTab.overdue);

        expect(
          controller.visibleGroups.values.expand((group) => group),
          isEmpty,
        );

        now = dueAt.add(const Duration(seconds: 1));

        expect(
          controller.visibleGroups.values
              .expand((group) => group)
              .map((instance) => instance.task.id),
          contains('timed'),
        );
      },
    );

    test(
      'invalidates visible tasks when switching users and clearing',
      () async {
        repository.tasks.addAll([
          Task(
            id: 'guest-task',
            userId: 'guest',
            title: 'Guest task',
            createdAt: now,
            updatedAt: now,
          ),
          Task(
            id: 'account-task',
            userId: 'account',
            title: 'Account task',
            createdAt: now,
            updatedAt: now,
          ),
        ]);
        await controller.loadTasks();
        expect(
          controller.visibleGroups.values
              .expand((group) => group)
              .map((instance) => instance.task.id),
          contains('guest-task'),
        );

        await controller.loadTasks(userId: 'account');
        expect(
          controller.visibleGroups.values
              .expand((group) => group)
              .map((instance) => instance.task.id),
          contains('account-task'),
        );
        expect(
          controller.visibleGroups.values
              .expand((group) => group)
              .map((instance) => instance.task.id),
          isNot(contains('guest-task')),
        );

        controller.clearLocalTasks();
        expect(controller.hasVisibleItems, isFalse);
        expect(
          controller.visibleGroups.values.expand((group) => group),
          isEmpty,
        );
      },
    );

    test(
      'failed load notifies once for the failure state transition',
      () async {
        repository.failLoad = true;
        var notifications = 0;
        controller.addListener(() => notifications++);

        await controller.loadTasks();

        // One notification for loading and one for the error/failure state.
        expect(notifications, 2);
      },
    );

    test('header counts a repeating task once and every future task', () async {
      Task task(String id, DateTime? due, {bool repeats = false}) => Task(
        id: id,
        userId: 'guest',
        title: id,
        dueDate: due,
        recurrenceRule: repeats
            ? RecurrenceRule(frequency: RecurrenceFrequency.daily)
            : null,
        createdAt: now,
        updatedAt: now,
      );
      final tomorrow = DateTime(2025, 1, 2);

      repository.tasks.add(task('repeats later', tomorrow, repeats: true));
      await controller.loadTasks();
      expect(controller.instances.length, greaterThan(1));
      expect(controller.stats.todo, 1);

      repository.tasks.addAll([
        task('repeats now', now, repeats: true),
        task('tomorrow', tomorrow),
      ]);
      await controller.loadTasks();
      expect(controller.stats.todo, 3);
    });

    test('lists open undated tasks, newest first', () async {
      Task task(String id, int day, {DateTime? due, bool done = false}) => Task(
        id: id,
        userId: 'guest',
        title: id,
        dueDate: due,
        completedAt: done ? now : null,
        createdAt: DateTime(2024, 12, day),
        updatedAt: now,
      );
      repository.tasks.addAll([
        task('old', 1),
        task('new', 2),
        task('dated', 3, due: now),
        task('done', 4, done: true),
      ]);
      await controller.loadTasks();
      expect(controller.undatedInstances.map((i) => i.task.id), ['new', 'old']);
    });

    test('tracks a pending add and exposes the saved task', () async {
      await controller.loadTasks();
      final pending = Completer<Result<void>>();
      repository.onAdd = (_) => pending.future;
      final add = controller.addNewTask(title: 'New task');
      expect(controller.hasPendingOperations, isTrue);
      pending.complete(const Ok(null));
      expect(await add, isTrue);
      expect(controller.hasPendingOperations, isFalse);
      expect(controller.instances.single.task.title, 'New task');
    });
  });
}
