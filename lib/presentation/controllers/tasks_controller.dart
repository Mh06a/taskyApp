import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/core/enums/async_status.dart';
import 'package:tasky/core/enums/due_group.dart';
import 'package:tasky/core/enums/task_sort.dart';
import 'package:tasky/core/enums/task_status_filter.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/domain/entities/task_query.dart';
import 'package:tasky/domain/entities/task_stats.dart';
import 'package:tasky/domain/usecases/auth/get_current_user.dart';
import 'package:tasky/domain/usecases/tasks/add_task.dart';
import 'package:tasky/domain/usecases/tasks/complete_task_occurrence.dart';
import 'package:tasky/domain/usecases/tasks/delete_task.dart';
import 'package:tasky/domain/usecases/tasks/filter_and_sort_tasks.dart';
import 'package:tasky/domain/usecases/tasks/get_task_instances.dart';
import 'package:tasky/domain/usecases/tasks/get_tasks.dart';
import 'package:tasky/domain/usecases/notifications/reschedule_all_reminders.dart';
import 'package:tasky/domain/usecases/tasks/get_task_stats.dart';
import 'package:tasky/domain/usecases/tasks/group_tasks_by_due_date.dart';
import 'package:tasky/domain/usecases/tasks/restore_task.dart';
import 'package:tasky/domain/usecases/tasks/toggle_task_done.dart';
import 'package:tasky/domain/usecases/tasks/update_task.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/screens/tasks/models/task_action_result.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';

/// Holds the user's task instances (one-off tasks and the occurrences of
/// recurring tasks) and prepares them for the Home and Tasks screens.
class TasksController extends ChangeNotifier with ErrorMessageMixin {
  TasksController({
    required GetCurrentUser getCurrentUser,
    required GetTaskInstances getTaskInstances,
    GetTasks? getTasks,
    RescheduleAllReminders? rescheduleAllReminders,
    required AddTask addTask,
    required UpdateTask updateTask,
    required DeleteTask deleteTask,
    required ToggleTaskDone toggleTaskDone,
    required CompleteTaskOccurrence completeTaskOccurrence,
    required RestoreTask restoreTask,
    required FilterAndSortTasks filterAndSortTasks,
    required GroupTasksByDueDate groupTasksByDueDate,
    required GetTaskStats getTaskStats,
    Clock clock = DateTime.now,
  }) : _getCurrentUser = getCurrentUser,
       _getTaskInstances = getTaskInstances,
       _getTasks = getTasks,
       _rescheduleAllReminders = rescheduleAllReminders,
       _addTask = addTask,
       _updateTask = updateTask,
       _deleteTask = deleteTask,
       _toggleTaskDone = toggleTaskDone,
       _completeTaskOccurrence = completeTaskOccurrence,
       _restoreTask = restoreTask,
       _filterAndSortTasks = filterAndSortTasks,
       _groupTasksByDueDate = groupTasksByDueDate,
       _getTaskStats = getTaskStats,
       _clock = clock;

  static const int _lookAheadDays = 30;
  static const int _missedRepeatDays = 7;
  static const int _completedDays = 30;

  final GetCurrentUser _getCurrentUser;
  final GetTaskInstances _getTaskInstances;
  final GetTasks? _getTasks;
  final RescheduleAllReminders? _rescheduleAllReminders;
  final AddTask _addTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final ToggleTaskDone _toggleTaskDone;
  final CompleteTaskOccurrence _completeTaskOccurrence;
  final RestoreTask _restoreTask;
  final FilterAndSortTasks _filterAndSortTasks;
  final GroupTasksByDueDate _groupTasksByDueDate;
  final GetTaskStats _getTaskStats;
  final Clock _clock;

  String? _userId;
  List<TaskInstance> _instances = <TaskInstance>[];
  TaskQuery _query = const TaskQuery(sort: TaskSort.dueDate);
  TasksTab _tab = TasksTab.all;
  AsyncStatus _loadStatus = AsyncStatus.initial;
  final Set<String> _busyKeys = <String>{};
  int _pendingSaves = 0;
  int _loadRequestId = 0;
  bool _disposed = false;
  bool _refreshing = false;

  List<TaskInstance>? _visibleCache;

  // State

  List<TaskInstance> get instances => List.unmodifiable(_instances);
  bool get hasTasks => _instances.isNotEmpty;
  TaskQuery get query => _query;
  TasksTab get tab => _tab;
  AsyncStatus get loadStatus => _loadStatus;
  bool get isLoading => _loadStatus == AsyncStatus.loading;
  bool get isSaving => _pendingSaves > 0;
  bool get hasPendingOperations => _pendingSaves > 0 || _busyKeys.isNotEmpty;
  bool isBusy(TaskInstance instance) => _busyKeys.contains(instance.key);
  bool isTaskBusy(String taskId) =>
      _busyKeys.any((key) => key == taskId || key.startsWith('$taskId@'));
  DateTime get currentTime => _clock();
  String? get activeUserId => _userId;

  // Tasks screen

  /// Counts for the Tasks header. A repeating task counts as one open task,
  /// however many of its future occurrences are listed.
  TaskStats get stats {
    final now = _clock();
    final today = now.dateOnly;
    bool isFutureRepeat(TaskInstance instance) {
      final date = instance.date;
      return instance.isRecurring &&
          !instance.isDone &&
          date != null &&
          date.dateOnly.isAfter(today);
    }

    final countedSeries = {
      for (final instance in _instances)
        if (instance.isRecurring &&
            !instance.isDone &&
            !isFutureRepeat(instance))
          instance.task.id,
    };
    final counted = _instances
        .where(
          (instance) =>
              !isFutureRepeat(instance) || countedSeries.add(instance.task.id),
        )
        .toList();

    return _getTaskStats.forInstances(counted, now);
  }

  /// Open items for the active tab, grouped by when they are due.
  Map<DueGroup, List<TaskInstance>> get visibleGroups {
    return _groupTasksByDueDate.forInstances(_visible, _clock());
  }

  /// Completed items for the active tab.
  List<TaskInstance> get visibleCompleted {
    return _visible.where((instance) => instance.isDone).toList();
  }

  bool get hasVisibleItems => _visible.isNotEmpty;

  bool get hasCompleted => _instances.any((instance) => instance.isDone);

  List<TaskInstance> get _visible {
    if (_tab != TasksTab.overdue) {
      final cached = _visibleCache;
      if (cached != null) return cached;
    }

    final now = _clock();
    final filtered = _filterAndSortTasks.forInstances(
      _instances,
      _query.copyWith(status: _statusFilterFor(_tab)),
    );
    final result = _tab == TasksTab.overdue
        ? filtered.where((instance) => instance.isOverdue(now)).toList()
        : filtered;

    if (_tab == TasksTab.overdue) return result;
    return _visibleCache = result;
  }

  TaskStatusFilter _statusFilterFor(TasksTab tab) {
    return switch (tab) {
      TasksTab.all => TaskStatusFilter.all,
      TasksTab.open || TasksTab.overdue => TaskStatusFilter.todo,
      TasksTab.completed => TaskStatusFilter.done,
    };
  }

  // Home screen

  /// What needs attention now: open overdue items and everything due today.
  /// Items already done today come last.
  List<TaskInstance> todayInstancesFor(DateTime now) {
    final items = _instances
        .where((i) => i.isOverdue(now) || i.isDueToday(now))
        .toList();
    final sorted = _filterAndSortTasks.forInstances(
      items,
      const TaskQuery(sort: TaskSort.dueDate),
    );

    return [
      ...sorted.where((i) => !i.isDone),
      ...sorted.where((i) => i.isDone),
    ];
  }

  /// Open items due after today, soonest first.
  List<TaskInstance> upcomingInstancesFor(DateTime now) {
    final today = now.dateOnly;
    final items = _instances.where((i) {
      final date = i.date;
      return !i.isDone && date != null && date.dateOnly.isAfter(today);
    }).toList();

    return _filterAndSortTasks.forInstances(
      items,
      const TaskQuery(sort: TaskSort.dueDate),
    );
  }

  /// Open tasks without a date, newest first, so a task saved with only a
  /// title shows up on Home right away.
  List<TaskInstance> get undatedInstances {
    return _filterAndSortTasks.forInstances(
      _instances.where((i) => !i.isDone && i.date == null).toList(),
      const TaskQuery(sort: TaskSort.newest),
    );
  }

  TaskStats todayStatsFor(DateTime now) {
    final items = _instances.where((i) => i.isDueToday(now)).toList();

    return _getTaskStats.forInstances(items, now);
  }

  // Lookup

  /// The occurrence of [taskId] on [date]. Without a date, as when a reminder
  /// is tapped, the latest one that is already due.
  TaskInstance? findInstance(String taskId, DateTime? date) {
    final now = _clock();
    TaskInstance? first;
    TaskInstance? latestDue;

    for (final instance in _instances) {
      if (instance.task.id != taskId) continue;
      final at = instance.date;

      if (date != null) {
        if (at?.dateOnly == date.dateOnly) return instance;
        continue;
      }

      first ??= instance;
      if (at == null || at.isAfter(now)) continue;
      final best = latestDue?.date;
      if (best == null || at.isAfter(best)) latestDue = instance;
    }

    return latestDue ?? first;
  }

  // Load

  Future<void> loadTasks({String? userId}) async {
    final requestId = ++_loadRequestId;

    _loadStatus = AsyncStatus.loading;
    final hadError = errorMessage != null;
    clearError();
    if (!hadError) _notify();

    try {
      final resolvedUserId = await _resolveUserId(userId);
      if (_disposed || requestId != _loadRequestId) return;

      if (resolvedUserId == null) {
        _failLoad();
        return;
      }

      if (_userId != resolvedUserId) {
        _userId = resolvedUserId;
        _instances = <TaskInstance>[];
        _visibleCache = null;
      }

      final ok = await _fetch(resolvedUserId, requestId);
      if (_disposed || requestId != _loadRequestId) return;

      if (ok) {
        _loadStatus = AsyncStatus.success;
        await refreshReminders();
        _notify();
      } else {
        _failLoad();
      }
    } catch (error) {
      if (_disposed || requestId != _loadRequestId) return;
      debugPrint('Tasks load threw an exception: $error');
      _failLoad();
    }
  }

  /// Brings the list and reminders up to date without a loading state, for
  /// example when the app returns to the foreground on a later day.
  Future<void> refresh() async {
    if (_disposed ||
        _refreshing ||
        _loadStatus != AsyncStatus.success ||
        hasPendingOperations) {
      return;
    }
    _refreshing = true;
    try {
      await _reload();
      await refreshReminders();
    } finally {
      _refreshing = false;
    }
  }

  /// Reconciles OS reminders against the active user's stored tasks.
  /// Reminder failures are logged by the notification use case/repository and
  /// never block task loading or editing.
  Future<void> refreshReminders() async {
    final userId = _userId;
    final getTasks = _getTasks;
    final rescheduleAll = _rescheduleAllReminders;
    if (_disposed ||
        userId == null ||
        getTasks == null ||
        rescheduleAll == null) {
      return;
    }

    try {
      final tasksResult = await getTasks(userId);
      if (_disposed) return;
      if (tasksResult.isErr) {
        debugPrint(
          'Could not load tasks for reminder reconciliation: '
          '${tasksResult.failureOrNull}',
        );
        return;
      }

      final result = await rescheduleAll(
        tasksResult.valueOrNull ?? const <Task>[],
      );
      if (result.isErr) {
        debugPrint('Reminder reconciliation failed: ${result.failureOrNull}');
      }
    } catch (error, stackTrace) {
      debugPrint('Reminder reconciliation threw: $error\n$stackTrace');
    }
  }

  Future<String?> _resolveUserId(String? userId) async {
    final given = userId?.trim();
    if (given != null && given.isNotEmpty) return given;

    final result = await _getCurrentUser();
    final id = result.valueOrNull?.id.trim();

    return (id == null || id.isEmpty) ? null : id;
  }

  void _failLoad() {
    _loadStatus = AsyncStatus.failure;
    const message = UiMessage.couldNotLoadTasks;
    final alreadyShowingMessage = errorMessage == message;
    errorMessage = message;
    if (alreadyShowingMessage) _notify();
  }

  /// Reads the instances from the domain and stores them.
  /// Returns false when the read failed or was superseded.
  Future<bool> _fetch(String userId, int requestId) async {
    final today = _clock().dateOnly;
    final result = await _getTaskInstances(
      userId: userId,
      from: DateTime(1),
      to: today.addCalendarDays(_lookAheadDays),
    );

    if (_disposed || requestId != _loadRequestId) return false;

    return result.when(
      ok: (items) {
        _instances = items.where((item) => _isListed(item, today)).toList();
        _visibleCache = null;
        return true;
      },
      err: (failure) {
        debugPrint('Tasks load failed: $failure');
        return false;
      },
    );
  }

  /// Old items are only hidden from the list, never deleted.
  bool _isListed(TaskInstance item, DateTime today) {
    final completedAt = item.completedAt;
    if (completedAt != null) {
      return !completedAt.isBefore(today.addCalendarDays(-_completedDays));
    }

    final date = item.date;
    if (!item.isRecurring || date == null) return true;
    return !date.isBefore(today.addCalendarDays(-_missedRepeatDays));
  }

  /// Refreshes the list after a change without showing a loading state.
  Future<void> _reload() async {
    final userId = _userId;
    if (userId == null || _disposed) return;

    final requestId = ++_loadRequestId;
    try {
      if (await _fetch(userId, requestId)) {
        _loadStatus = AsyncStatus.success;
      }
    } catch (error) {
      debugPrint('Tasks reload threw an exception: $error');
    }
    _notify();
  }

  // Add

  Future<bool> addNewTask({
    required String title,
    String description = '',
    bool isImportant = false,
    DateTime? dueDate,
    bool hasDueTime = false,
    RecurrenceRule? recurrenceRule,
  }) {
    final userId = _userId;
    if (_disposed || userId == null) {
      errorMessage = UiMessage.couldNotSaveTask;
      return Future.value(false);
    }

    return _save(
      action: () => _addTask(
        title: title,
        userId: userId,
        description: description,
        isImportant: isImportant,
        dueDate: dueDate,
        hasDueTime: hasDueTime,
        recurrenceRule: recurrenceRule,
      ),
      label: 'Task save',
      failureMessage: UiMessage.couldNotSaveTask,
    );
  }

  // Update

  Future<bool> updateExistingTask(Task task) {
    if (_disposed || task.userId != _userId) return Future.value(false);

    return _save(
      action: () => _updateTask(task),
      label: 'Task update',
      failureMessage: UiMessage.couldNotUpdateTask,
    );
  }

  // Toggle

  Future<TaskActionResult> toggleDone(TaskInstance instance) async {
    if (_disposed || instance.task.userId != _userId) {
      return TaskActionResult.ignored;
    }
    if (!_busyKeys.add(instance.key)) return TaskActionResult.ignored;

    _notify();

    try {
      final success = await _perform(
        action: () => _toggleAction(instance),
        label: 'Task toggle',
        failureMessage: UiMessage.couldNotSaveTaskStatus,
      );

      return success ? TaskActionResult.success : TaskActionResult.failed;
    } finally {
      _busyKeys.remove(instance.key);
      _notify();
    }
  }

  Future<Result<Object?>> _toggleAction(TaskInstance instance) async {
    final date = instance.date;
    if (instance.isRecurring && date != null) {
      return _completeTaskOccurrence(
        parentTaskId: instance.task.id,
        userId: instance.task.userId,
        occurrenceDate: date,
        isDone: !instance.isDone,
      );
    }

    return _toggleTaskDone(instance.task);
  }

  // Delete

  Future<bool> removeTask(Task task) async {
    if (_disposed || task.userId != _userId) return false;
    if (!_busyKeys.add(task.id)) return false;

    _notify();

    try {
      return await _perform(
        action: () => _deleteTask(task.id, task.userId),
        label: 'Task delete',
        failureMessage: UiMessage.couldNotDeleteTask,
      );
    } finally {
      _busyKeys.remove(task.id);
      _notify();
    }
  }

  // Restore

  Future<bool> restoreTask(Task task) async {
    if (_disposed || task.userId != _userId) return false;
    if (!_busyKeys.add(task.id)) return false;

    _notify();

    try {
      return await _perform(
        action: () => _restoreTask(task),
        label: 'Task restore',
        failureMessage: UiMessage.couldNotRestoreTask,
      );
    } finally {
      _busyKeys.remove(task.id);
      _notify();
    }
  }

  // Query

  void search(String value) {
    _updateQuery(_query.copyWith(searchText: value));
  }

  void changeTab(TasksTab tab) {
    if (_tab == tab) return;

    _tab = tab;
    _visibleCache = null;
    _notify();
  }

  void changeSort(TaskSort sort) {
    _updateQuery(_query.copyWith(sort: sort));
  }

  /// Applies sort and tab together, as chosen in the sort-and-filter sheet.
  void applyFilters({required TaskSort sort, required TasksTab tab}) {
    final updatedQuery = _query.copyWith(sort: sort);
    if (_tab == tab && _query == updatedQuery) return;

    _tab = tab;
    _query = updatedQuery;
    _visibleCache = null;
    _notify();
  }

  void resetFilters() {
    const defaultQuery = TaskQuery(sort: TaskSort.dueDate);
    if (_tab == TasksTab.all && _query == defaultQuery) return;

    _tab = TasksTab.all;
    _query = defaultQuery;
    _visibleCache = null;
    _notify();
  }

  // Local data

  void clearLocalTasks() {
    // Invalidate any load request that has not completed yet.
    _loadRequestId++;

    _instances = <TaskInstance>[];
    _query = const TaskQuery(sort: TaskSort.dueDate);
    _tab = TasksTab.all;
    _visibleCache = null;
    _loadStatus = AsyncStatus.success;
    final hadError = errorMessage != null;
    clearError();
    if (!hadError) _notify();
    unawaited(refreshReminders());
  }

  // Helpers

  void _updateQuery(TaskQuery query) {
    if (_query == query) return;

    _query = query;
    _visibleCache = null;
    _notify();
  }

  Future<bool> _save({
    required Future<Result<Object?>> Function() action,
    required String label,
    required UiMessage failureMessage,
  }) async {
    _pendingSaves++;
    _notify();

    try {
      return await _perform(
        action: action,
        label: label,
        failureMessage: failureMessage,
      );
    } finally {
      _pendingSaves--;
      _notify();
    }
  }

  Future<bool> _perform({
    required Future<Result<Object?>> Function() action,
    required String label,
    required UiMessage failureMessage,
  }) async {
    clearError();

    try {
      final result = await action();
      if (_disposed) return false;

      if (result.isErr) {
        debugPrint('$label failed: ${result.failureOrNull}');
        errorMessage = failureMessage;
        return false;
      }

      await _reload();
      return true;
    } catch (error) {
      if (_disposed) return false;
      debugPrint('$label threw an exception: $error');
      errorMessage = failureMessage;
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _loadRequestId++;
    disposeErrorMessages();
    super.dispose();
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }
}
