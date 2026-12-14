import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/task_occurrences_table.dart';
import 'package:tasky/data/constants/tasks_table.dart';
import 'package:tasky/data/datasources/local/tasks_local_data_source.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/services/database_service.dart';

final class TasksLocalDataSourceImpl implements TasksLocalDataSource {
  TasksLocalDataSourceImpl(this._databaseService);

  final DatabaseService _databaseService;
  final _changeController = StreamController<String>.broadcast();

  void _notifyChange(String userId) {
    _changeController.add(userId);
  }

  @override
  Future<List<TaskModel>> getTasks(String userId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      TasksTable.name,
      where: '${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0',
      whereArgs: [userId],
      orderBy: '${TasksTable.createdAt} DESC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  @override
  Stream<List<TaskModel>> watchTasks(String userId) {
    late final StreamController<List<TaskModel>> controller;
    StreamSubscription<String>? subscription;
    var generation = 0;

    // Only the newest query may emit, so a slow older read can never replace a
    // newer list.
    Future<void> emit() async {
      final current = ++generation;
      try {
        final tasks = await getTasks(userId);
        if (current == generation && !controller.isClosed) {
          controller.add(tasks);
        }
      } catch (error, stackTrace) {
        if (!controller.isClosed) controller.addError(error, stackTrace);
      }
    }

    controller = StreamController<List<TaskModel>>(
      onListen: () {
        subscription = _changeController.stream
            .where((changedUserId) => changedUserId == userId)
            .listen((_) => emit());
        emit();
      },
      onCancel: () async {
        await subscription?.cancel();
        await controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Future<TaskModel?> getTaskById(String id, String userId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      TasksTable.name,
      where:
          '${TasksTable.id} = ? AND ${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0',
      whereArgs: [id, userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TaskModel.fromMap(rows.first);
  }

  @override
  Future<void> insertTask(TaskModel task) async {
    final db = await _databaseService.database;

    final existing = await db.query(
      TasksTable.name,
      columns: [TasksTable.id, TasksTable.userId],
      where: '${TasksTable.id} = ?',
      whereArgs: [task.id],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final existingUserId = existing.first[TasksTable.userId] as String?;
      if (existingUserId != null && existingUserId != task.userId) {
        throw StorageException(
          'Task ID conflict: task ${task.id} belongs to another user ($existingUserId).',
        );
      }
      final updated = await updateTask(task);
      if (!updated) {
        throw StorageException(
          'Task ${task.id} already exists but is deleted. Restore it instead.',
        );
      }
      return;
    }

    await db.insert(
      TasksTable.name,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    _notifyChange(task.userId);
  }

  @override
  Future<bool> updateTask(TaskModel task) async {
    final db = await _databaseService.database;

    final existing = await db.query(
      TasksTable.name,
      columns: [TasksTable.id, TasksTable.userId],
      where: '${TasksTable.id} = ?',
      whereArgs: [task.id],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final existingUserId = existing.first[TasksTable.userId] as String?;
      if (existingUserId != null && existingUserId != task.userId) {
        throw StorageException(
          'Task update conflict: task ${task.id} belongs to another user ($existingUserId).',
        );
      }
    }

    final updatedRows = await db.update(
      TasksTable.name,
      task.toMap(),
      where:
          '${TasksTable.id} = ? AND ${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0',
      whereArgs: [task.id, task.userId],
    );
    if (updatedRows > 0) _notifyChange(task.userId);
    return updatedRows > 0;
  }

  @override
  Future<bool> deleteTask(String id, String userId, DateTime deletedAt) async {
    final db = await _databaseService.database;
    bool success = false;

    await db.transaction((txn) async {
      final updatedRows = await txn.update(
        TasksTable.name,
        {
          TasksTable.isDeleted: 1,
          TasksTable.deletedAt: deletedAt.millisecondsSinceEpoch,
          TasksTable.updatedAt: deletedAt.millisecondsSinceEpoch,
        },
        where:
            '${TasksTable.id} = ? AND ${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0',
        whereArgs: [id, userId],
      );

      if (updatedRows == 0) {
        success = false;
        return;
      }

      success = true;

      // Soft-delete active occurrences for this parent task
      await txn.update(
        TaskOccurrencesTable.name,
        {
          TaskOccurrencesTable.isDeleted: 1,
          TaskOccurrencesTable.updatedAt: deletedAt.millisecondsSinceEpoch,
        },
        where:
            '${TaskOccurrencesTable.parentTaskId} = ? AND ${TaskOccurrencesTable.userId} = ? AND ${TaskOccurrencesTable.isDeleted} = 0',
        whereArgs: [id, userId],
      );
    });

    if (success) {
      _notifyChange(userId);
    }
    return success;
  }

  @override
  Future<bool> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  ) async {
    final db = await _databaseService.database;
    bool success = false;

    await db.transaction((txn) async {
      final rows = await txn.query(
        TasksTable.name,
        where: '${TasksTable.id} = ? AND ${TasksTable.userId} = ?',
        whereArgs: [id, userId],
        limit: 1,
      );

      if (rows.isEmpty) {
        success = false;
        return;
      }

      final parentDeletedAtMs = rows.first[TasksTable.deletedAt] as int?;

      final updatedRows = await txn.update(
        TasksTable.name,
        {
          TasksTable.isDeleted: 0,
          TasksTable.deletedAt: null,
          TasksTable.updatedAt: restoredAt.millisecondsSinceEpoch,
        },
        where: '${TasksTable.id} = ? AND ${TasksTable.userId} = ?',
        whereArgs: [id, userId],
      );

      if (updatedRows == 0) {
        success = false;
        return;
      }

      success = true;

      // Restore ONLY occurrences deleted AS A RESULT of parent deletion (matching parentDeletedAtMs)
      if (parentDeletedAtMs != null) {
        await txn.update(
          TaskOccurrencesTable.name,
          {
            TaskOccurrencesTable.isDeleted: 0,
            TaskOccurrencesTable.updatedAt: restoredAt.millisecondsSinceEpoch,
          },
          where:
              '${TaskOccurrencesTable.parentTaskId} = ? AND ${TaskOccurrencesTable.userId} = ? AND ${TaskOccurrencesTable.isDeleted} = 1 AND ${TaskOccurrencesTable.updatedAt} = ?',
          whereArgs: [id, userId, parentDeletedAtMs],
        );
      }
    });

    if (success) {
      _notifyChange(userId);
    }
    return success;
  }

  @override
  Future<List<TaskModel>> getPendingSyncTasks(String userId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      TasksTable.name,
      where: '${TasksTable.userId} = ?',
      whereArgs: [userId],
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  @override
  Future<void> upsertTasks(String userId, List<TaskModel> tasks) async {
    if (tasks.isEmpty) return;
    final db = await _databaseService.database;

    await db.transaction((txn) async {
      for (final task in tasks) {
        if (task.userId == userId) {
          final existing = await txn.query(
            TasksTable.name,
            columns: [TasksTable.id, TasksTable.userId],
            where: '${TasksTable.id} = ?',
            whereArgs: [task.id],
            limit: 1,
          );

          if (existing.isNotEmpty) {
            final existingUserId = existing.first[TasksTable.userId] as String?;
            if (existingUserId != null && existingUserId != userId) {
              throw StorageException(
                'Upsert conflict: task ${task.id} belongs to another user ($existingUserId).',
              );
            }
            await txn.update(
              TasksTable.name,
              task.toMap(),
              where: '${TasksTable.id} = ? AND ${TasksTable.userId} = ?',
              whereArgs: [task.id, userId],
            );
          } else {
            await txn.insert(
              TasksTable.name,
              task.toMap(),
              conflictAlgorithm: ConflictAlgorithm.abort,
            );
          }
        }
      }
    });

    _notifyChange(userId);
  }
}
