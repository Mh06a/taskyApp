import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/datasources/local/avatar_storage_data_source.dart';
import 'package:tasky/data/datasources/local/profile_local_data_source.dart';
import 'package:tasky/data/models/user_profile_model.dart';
import 'package:tasky/data/services/database_service.dart';

final class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  const ProfileLocalDataSourceImpl(this._databaseService, this._avatarStorage);

  final DatabaseService _databaseService;
  final AvatarStorageDataSource _avatarStorage;

  @override
  Future<UserProfileModel?> getProfile(String userId) async {
    final db = await _databaseService.database;

    final rows = await db.query(
      ProfileTable.name,
      where: '${ProfileTable.userId} = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final row = rows.first;
    final avatarFileName = row[ProfileTable.avatarFile];

    final avatarPath = avatarFileName is String
        ? await _avatarStorage.resolve(avatarFileName)
        : null;

    return UserProfileModel.fromMap(row, avatarPath: avatarPath);
  }

  @override
  Future<void> saveProfile(UserProfileModel profile) async {
    final db = await _databaseService.database;
    final avatarPath = profile.avatarPath;

    String? avatarFileName;
    if (avatarPath != null) {
      avatarFileName = await _avatarStorage.fileNameIfOwned(avatarPath);
      if (avatarFileName == null) {
        throw const StorageException(
          'Avatar file is invalid or not owned by the application.',
        );
      }
    }

    final existingRows = await db.query(
      ProfileTable.name,
      where: '${ProfileTable.userId} = ?',
      whereArgs: [profile.userId],
      limit: 1,
    );

    final data = profile.toMap(avatarFileName: avatarFileName);

    if (existingRows.isNotEmpty) {
      // A new local avatar that has not been uploaded yet keeps the previous
      // cloud path, so the old cloud file can still be replaced on the next
      // sync. When the avatar was removed (no local path) the cleared cloud
      // path is stored as given, so the removal reaches the cloud too.
      if (avatarPath != null && data[ProfileTable.avatarStoragePath] == null) {
        data[ProfileTable.avatarStoragePath] =
            existingRows.first[ProfileTable.avatarStoragePath];
      }

      await db.update(
        ProfileTable.name,
        data,
        where: '${ProfileTable.userId} = ?',
        whereArgs: [profile.userId],
      );
    } else {
      await db.insert(
        ProfileTable.name,
        data,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    }
  }

  @override
  Future<void> clearProfile(String userId) async {
    final db = await _databaseService.database;
    final avatarPath = (await getProfile(userId))?.avatarPath;

    await db.delete(
      ProfileTable.name,
      where: '${ProfileTable.userId} = ?',
      whereArgs: [userId],
    );

    if (avatarPath == null) return;

    try {
      await _avatarStorage.deleteIfOwned(avatarPath);
    } on FileSystemException {
      // Avatar cleanup is best-effort.
    }
  }
}
