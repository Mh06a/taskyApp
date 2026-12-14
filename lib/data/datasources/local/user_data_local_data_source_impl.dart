import 'dart:io';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/constants/task_occurrences_table.dart';
import 'package:tasky/data/constants/tasks_table.dart';
import 'package:tasky/data/datasources/local/avatar_storage_data_source.dart';
import 'package:tasky/data/datasources/local/user_data_local_data_source.dart';
import 'package:tasky/data/services/database_service.dart';

final class UserDataLocalDataSourceImpl implements UserDataLocalDataSource {
  const UserDataLocalDataSourceImpl(this._databaseService, this._avatarStorage);

  final DatabaseService _databaseService;
  final AvatarStorageDataSource _avatarStorage;

  @override
  Future<void> clearAllUserData(String userId) async {
    final db = await _databaseService.database;

    // Resolve avatar path before starting transaction
    final profileRows = await db.query(
      ProfileTable.name,
      where: '${ProfileTable.userId} = ?',
      whereArgs: [userId],
      limit: 1,
    );

    String? avatarPath;
    if (profileRows.isNotEmpty) {
      final avatarFileName = profileRows.first[ProfileTable.avatarFile];
      if (avatarFileName is String) {
        avatarPath = await _avatarStorage.resolve(avatarFileName);
      }
    }

    // Atomically delete occurrences FIRST, tasks SECOND, profile THIRD in a single transaction
    await db.transaction((txn) async {
      await txn.execute(
        '''
        DELETE FROM ${TaskOccurrencesTable.name}
        WHERE ${TaskOccurrencesTable.userId} = ?
           OR ${TaskOccurrencesTable.parentTaskId} IN (
             SELECT ${TasksTable.id} FROM ${TasksTable.name} WHERE ${TasksTable.userId} = ?
           )
      ''',
        [userId, userId],
      );

      await txn.delete(
        TasksTable.name,
        where: '${TasksTable.userId} = ?',
        whereArgs: [userId],
      );

      await txn.delete(
        ProfileTable.name,
        where: '${ProfileTable.userId} = ?',
        whereArgs: [userId],
      );
    });

    // Best-effort avatar file cleanup only after transaction commits
    if (avatarPath != null) {
      try {
        await _avatarStorage.deleteIfOwned(avatarPath);
      } on FileSystemException {
        // Best effort.
      }
    }
  }
}
