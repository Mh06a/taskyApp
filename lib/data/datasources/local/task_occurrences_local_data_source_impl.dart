import 'package:sqflite/sqflite.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/task_occurrences_table.dart';
import 'package:tasky/data/constants/tasks_table.dart';
import 'package:tasky/data/datasources/local/task_occurrences_local_data_source.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/data/services/database_service.dart';

final class TaskOccurrencesLocalDataSourceImpl
    implements TaskOccurrencesLocalDataSource {
  const TaskOccurrencesLocalDataSourceImpl(this._databaseService);

  final DatabaseService _databaseService;

  @override
  Future<List<TaskOccurrenceModel>> getOccurrences(
    String parentTaskId,
    String userId,
  ) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      TaskOccurrencesTable.name,
      where:
          '${TaskOccurrencesTable.parentTaskId} = ? AND ${TaskOccurrencesTable.userId} = ? AND ${TaskOccurrencesTable.isDeleted} = 0',
      whereArgs: [parentTaskId, userId],
      orderBy: '${TaskOccurrencesTable.occurrenceDate} ASC',
    );
    return rows.map(TaskOccurrenceModel.fromMap).toList();
  }

  @override
  Future<List<TaskOccurrenceModel>> getActiveOccurrencesForUser(
    String userId,
  ) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      TaskOccurrencesTable.name,
      where:
          '${TaskOccurrencesTable.userId} = ? AND ${TaskOccurrencesTable.isDeleted} = 0',
      whereArgs: [userId],
      orderBy: '${TaskOccurrencesTable.occurrenceDate} ASC',
    );
    return rows.map(TaskOccurrenceModel.fromMap).toList();
  }

  @override
  Future<List<TaskOccurrenceModel>> getAllOccurrencesForUser(
    String userId,
  ) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      TaskOccurrencesTable.name,
      where: '${TaskOccurrencesTable.userId} = ?',
      whereArgs: [userId],
      orderBy: '${TaskOccurrencesTable.occurrenceDate} ASC',
    );
    return rows.map(TaskOccurrenceModel.fromMap).toList();
  }

  @override
  Future<void> saveOccurrence(TaskOccurrenceModel occurrence) async {
    final userId = occurrence.userId.trim();
    if (userId.isEmpty) {
      throw const StorageException('Occurrence user ID cannot be empty.');
    }

    final db = await _databaseService.database;
    await db.transaction((txn) async {
      final parentRows = await txn.query(
        TasksTable.name,
        columns: [TasksTable.id],
        where: '${TasksTable.id} = ? AND ${TasksTable.userId} = ?',
        whereArgs: [occurrence.parentTaskId, userId],
        limit: 1,
      );

      if (parentRows.isEmpty) {
        throw StorageException(
          'Parent task ${occurrence.parentTaskId} does not exist or is not owned by user $userId.',
        );
      }

      // Check the primary key independently. An ID must never be reused for
      // another logical occurrence or by another user.
      final sameIdRows = await txn.query(
        TaskOccurrencesTable.name,
        columns: [
          TaskOccurrencesTable.id,
          TaskOccurrencesTable.userId,
          TaskOccurrencesTable.parentTaskId,
          TaskOccurrencesTable.occurrenceDate,
        ],
        where: '${TaskOccurrencesTable.id} = ?',
        whereArgs: [occurrence.id],
        limit: 1,
      );

      if (sameIdRows.isNotEmpty) {
        final row = sameIdRows.first;
        final existingUserId = row[TaskOccurrencesTable.userId] as String?;
        final sameLogicalOccurrence =
            row[TaskOccurrencesTable.parentTaskId] == occurrence.parentTaskId &&
            row[TaskOccurrencesTable.occurrenceDate] ==
                occurrence.occurrenceDate.millisecondsSinceEpoch;

        if (existingUserId != userId) {
          throw StorageException(
            'Occurrence ID ${occurrence.id} is already owned by another user.',
          );
        }
        if (!sameLogicalOccurrence) {
          throw StorageException(
            'Occurrence ID ${occurrence.id} is already used by another occurrence.',
          );
        }
      }

      // The logical identity is (parent_task_id, occurrence_date). Search
      // globally because the local unique index is global as well; a row owned
      // by another user must be reported, never overwritten.
      final sameLogicalRows = await txn.query(
        TaskOccurrencesTable.name,
        columns: [TaskOccurrencesTable.id, TaskOccurrencesTable.userId],
        where:
            '${TaskOccurrencesTable.parentTaskId} = ? AND ${TaskOccurrencesTable.occurrenceDate} = ?',
        whereArgs: [
          occurrence.parentTaskId,
          occurrence.occurrenceDate.millisecondsSinceEpoch,
        ],
        limit: 1,
      );

      final values = occurrence.toMap(userId: userId);
      if (sameLogicalRows.isNotEmpty) {
        final row = sameLogicalRows.first;
        final existingId = row[TaskOccurrencesTable.id] as String;
        final existingUserId = row[TaskOccurrencesTable.userId] as String?;

        if (existingUserId != userId) {
          throw StorageException(
            'Occurrence for task ${occurrence.parentTaskId} on ${occurrence.occurrenceDate} belongs to another user.',
          );
        }

        final updatedRows = await txn.update(
          TaskOccurrencesTable.name,
          values,
          where:
              '${TaskOccurrencesTable.id} = ? AND ${TaskOccurrencesTable.userId} = ?',
          whereArgs: [existingId, userId],
        );
        if (updatedRows != 1) {
          throw StorageException(
            'Occurrence ${occurrence.id} could not be updated because its local record changed.',
          );
        }
        return;
      }

      await txn.insert(
        TaskOccurrencesTable.name,
        values,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    });
  }
}
