import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/constants/tasks_table.dart';
import 'package:tasky/data/services/database_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseService Migrations', () {
    test(
      'migrates schema version 3 database to the current version safely',
      () async {
        final dbPath = join(
          Directory.systemTemp.path,
          'test_migration_${DateTime.now().millisecondsSinceEpoch}.db',
        );

        try {
          final dbV3 = await openDatabase(
            dbPath,
            version: 3,
            onCreate: (db, version) async {
              await db.execute('''
              CREATE TABLE tasks (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                description TEXT NOT NULL DEFAULT '',
                priority TEXT NOT NULL DEFAULT 'normal',
                due_date INTEGER,
                has_due_time INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL,
                completed_at INTEGER
              )
            ''');

              await db.execute('''
              CREATE TABLE profiles (
                id INTEGER PRIMARY KEY,
                name TEXT NOT NULL,
                quote TEXT NOT NULL DEFAULT '',
                avatar_file TEXT
              )
            ''');
            },
          );

          await dbV3.insert('tasks', {
            'id': 'legacy_1',
            'title': 'Legacy High Priority Task',
            'description': 'Description',
            'priority': 'high',
            'created_at': 1736500000000,
          });

          await dbV3.insert('tasks', {
            'id': 'legacy_2',
            'title': 'Legacy Normal Task',
            'description': '',
            'priority': 'normal',
            'created_at': 1736500100000,
          });

          await dbV3.insert('profiles', {
            'id': 1,
            'name': 'Existing User',
            'quote': 'Hello',
          });

          await dbV3.close();

          final service = DatabaseService(path: dbPath);
          final upgradedDb = await service.database;

          final rows1 = await upgradedDb.query(
            TasksTable.name,
            where: '${TasksTable.id} = ?',
            whereArgs: ['legacy_1'],
          );
          expect(rows1.length, 1);
          expect(rows1.first[TasksTable.isImportant], 1);
          expect(rows1.first[TasksTable.userId], ProfileTable.guestUserId);
          expect(rows1.first[TasksTable.updatedAt], 1736500000000);

          final rows2 = await upgradedDb.query(
            TasksTable.name,
            where: '${TasksTable.id} = ?',
            whereArgs: ['legacy_2'],
          );
          expect(rows2.length, 1);
          expect(rows2.first[TasksTable.isImportant], 0);

          final profileRows = await upgradedDb.query(ProfileTable.name);
          expect(profileRows.length, 1);
          expect(
            profileRows.first[ProfileTable.userId],
            ProfileTable.guestUserId,
          );

          await service.close();
        } finally {
          final file = File(dbPath);
          if (await file.exists()) {
            await file.delete();
          }
        }
      },
    );

    test('migrates a schema version 2 database (no user columns)', () async {
      final dbPath = join(
        Directory.systemTemp.path,
        'test_migration_v2_${DateTime.now().millisecondsSinceEpoch}.db',
      );

      try {
        final dbV2 = await openDatabase(
          dbPath,
          version: 2,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE tasks (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                description TEXT NOT NULL DEFAULT '',
                priority TEXT NOT NULL DEFAULT 'normal',
                due_date INTEGER,
                has_due_time INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL,
                completed_at INTEGER
              )
            ''');
          },
        );
        await dbV2.insert('tasks', {
          'id': 'old_1',
          'title': 'Old',
          'created_at': 1736500000000,
        });
        await dbV2.close();

        final service = DatabaseService(path: dbPath);
        final db = await service.database;

        final tasks = await db.query(TasksTable.name);
        expect(tasks.length, 1);
        expect(tasks.first[TasksTable.userId], ProfileTable.guestUserId);

        final columns = await db.rawQuery('PRAGMA table_info(profiles)');
        expect(
          columns.where((c) => c['name'] == ProfileTable.userId).length,
          1,
        );

        await service.close();
      } finally {
        final file = File(dbPath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    });
  });
}
