import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tasky/data/constants/database_constants.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/constants/task_occurrences_table.dart';
import 'package:tasky/data/constants/tasks_table.dart';

class DatabaseService {
  DatabaseService({String? path}) : _path = path;

  final String? _path;

  Future<Database>? _opening;
  Future<void>? _closing;

  Future<Database> get database async {
    final closing = _closing;
    if (closing != null) {
      await closing;
    }

    final opening = _opening ??= _open();

    try {
      return await opening;
    } catch (_) {
      if (identical(_opening, opening)) {
        _opening = null;
      }
      rethrow;
    }
  }

  Future<void> close() async {
    final existingClosing = _closing;

    if (existingClosing != null) {
      await existingClosing;
      return;
    }

    final opening = _opening;
    if (opening == null) return;

    _opening = null;

    final closing = _closeDatabase(opening);
    _closing = closing;

    try {
      await closing;
    } finally {
      if (identical(_closing, closing)) {
        _closing = null;
      }
    }
  }

  Future<void> _closeDatabase(Future<Database> opening) async {
    final db = await opening;
    await db.close();
  }

  Future<Database> _open() async {
    final path =
        _path ?? join(await getDatabasesPath(), DatabaseConstants.name);

    return openDatabase(
      path,
      version: DatabaseConstants.version,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await db.transaction((txn) async {
      if (oldVersion < 3) {
        // The profile table as it was in version 3. Later versions add their
        // columns below; creating the current shape here would make those
        // ALTER statements fail with "duplicate column".
        await _createLegacyProfileTable(txn);
      }

      if (oldVersion < 4) {
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.userId} TEXT NOT NULL DEFAULT \'${ProfileTable.guestUserId}\'',
        );
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.isImportant} INTEGER NOT NULL DEFAULT 0',
        );
        await txn.execute(
          'UPDATE ${TasksTable.name} SET ${TasksTable.isImportant} = 1 WHERE LOWER(${TasksTable.priority}) = \'high\'',
        );
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.reminderTime} INTEGER',
        );
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.updatedAt} INTEGER',
        );
        await txn.execute(
          'UPDATE ${TasksTable.name} SET ${TasksTable.updatedAt} = ${TasksTable.createdAt} WHERE ${TasksTable.updatedAt} IS NULL',
        );
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.recurrenceRule} TEXT',
        );
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.isDeleted} INTEGER NOT NULL DEFAULT 0',
        );
        await txn.execute(
          'ALTER TABLE ${TasksTable.name} ADD COLUMN ${TasksTable.deletedAt} INTEGER',
        );

        await txn.execute('''
          CREATE TABLE IF NOT EXISTS ${TaskOccurrencesTable.name} (
            ${TaskOccurrencesTable.id} TEXT PRIMARY KEY,
            ${TaskOccurrencesTable.parentTaskId} TEXT NOT NULL,
            ${TaskOccurrencesTable.occurrenceDate} INTEGER NOT NULL,
            ${TaskOccurrencesTable.completedAt} INTEGER,
            ${TaskOccurrencesTable.updatedAt} INTEGER NOT NULL,
            ${TaskOccurrencesTable.isDeleted} INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await txn.execute(
          'ALTER TABLE ${ProfileTable.name} ADD COLUMN ${ProfileTable.userId} TEXT',
        );
        await txn.execute(
          'UPDATE ${ProfileTable.name} SET ${ProfileTable.userId} = \'${ProfileTable.guestUserId}\' WHERE ${ProfileTable.userId} IS NULL',
        );
        await txn.execute(
          'ALTER TABLE ${ProfileTable.name} ADD COLUMN ${ProfileTable.email} TEXT',
        );
        await txn.execute(
          'ALTER TABLE ${ProfileTable.name} ADD COLUMN ${ProfileTable.isGuest} INTEGER NOT NULL DEFAULT 1',
        );
        await txn.execute(
          'ALTER TABLE ${ProfileTable.name} ADD COLUMN ${ProfileTable.updatedAt} INTEGER',
        );

        await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_tasks_user_id ON ${TasksTable.name}(${TasksTable.userId})',
        );
        await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_tasks_user_updated ON ${TasksTable.name}(${TasksTable.userId}, ${TasksTable.updatedAt})',
        );
        await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_occurrences_parent ON ${TaskOccurrencesTable.name}(${TaskOccurrencesTable.parentTaskId})',
        );
      }

      if (oldVersion < 5) {
        await txn.execute(
          'ALTER TABLE ${TaskOccurrencesTable.name} ADD COLUMN ${TaskOccurrencesTable.userId} TEXT NOT NULL DEFAULT \'${ProfileTable.guestUserId}\'',
        );
        await txn.execute('''
          UPDATE ${TaskOccurrencesTable.name}
          SET ${TaskOccurrencesTable.userId} = (
            SELECT ${TasksTable.userId} FROM ${TasksTable.name}
            WHERE ${TasksTable.name}.${TasksTable.id} = ${TaskOccurrencesTable.name}.${TaskOccurrencesTable.parentTaskId}
          )
          WHERE EXISTS (
            SELECT 1 FROM ${TasksTable.name}
            WHERE ${TasksTable.name}.${TasksTable.id} = ${TaskOccurrencesTable.name}.${TaskOccurrencesTable.parentTaskId}
          )
        ''');

        await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_occurrences_user ON ${TaskOccurrencesTable.name}(${TaskOccurrencesTable.userId})',
        );
        await txn.execute(
          'CREATE UNIQUE INDEX IF NOT EXISTS idx_occurrences_parent_date ON ${TaskOccurrencesTable.name}(${TaskOccurrencesTable.parentTaskId}, ${TaskOccurrencesTable.occurrenceDate})',
        );
      }

      if (oldVersion < 6) {
        await txn.execute(
          'ALTER TABLE ${ProfileTable.name} ADD COLUMN ${ProfileTable.avatarStoragePath} TEXT',
        );
      }

      if (oldVersion < 7) {
        // Databases migrated from version 3 never got the UNIQUE constraint on
        // user_id that fresh databases have.
        await txn.execute(
          'CREATE UNIQUE INDEX IF NOT EXISTS idx_profiles_user_id ON ${ProfileTable.name}(${ProfileTable.userId})',
        );
      }
    });
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE ${TasksTable.name} (
      ${TasksTable.id} TEXT PRIMARY KEY,
      ${TasksTable.userId} TEXT NOT NULL DEFAULT '${ProfileTable.guestUserId}',
      ${TasksTable.title} TEXT NOT NULL,
      ${TasksTable.description} TEXT NOT NULL DEFAULT '',
      ${TasksTable.isImportant} INTEGER NOT NULL DEFAULT 0,
      ${TasksTable.priority} TEXT NOT NULL DEFAULT 'normal',
      ${TasksTable.dueDate} INTEGER,
      ${TasksTable.hasDueTime} INTEGER NOT NULL DEFAULT 0,
      ${TasksTable.reminderTime} INTEGER,
      ${TasksTable.createdAt} INTEGER NOT NULL,
      ${TasksTable.updatedAt} INTEGER NOT NULL,
      ${TasksTable.completedAt} INTEGER,
      ${TasksTable.recurrenceRule} TEXT,
      ${TasksTable.isDeleted} INTEGER NOT NULL DEFAULT 0,
      ${TasksTable.deletedAt} INTEGER
    )
  ''');

    await _createTaskOccurrencesTable(db);
    await _createProfileTable(db);
    await _createIndexes(db);
  }

  Future<void> _createTaskOccurrencesTable(DatabaseExecutor executor) async {
    await executor.execute('''
    CREATE TABLE IF NOT EXISTS ${TaskOccurrencesTable.name} (
      ${TaskOccurrencesTable.id} TEXT PRIMARY KEY,
      ${TaskOccurrencesTable.parentTaskId} TEXT NOT NULL,
      ${TaskOccurrencesTable.userId} TEXT NOT NULL DEFAULT '${ProfileTable.guestUserId}',
      ${TaskOccurrencesTable.occurrenceDate} INTEGER NOT NULL,
      ${TaskOccurrencesTable.completedAt} INTEGER,
      ${TaskOccurrencesTable.updatedAt} INTEGER NOT NULL,
      ${TaskOccurrencesTable.isDeleted} INTEGER NOT NULL DEFAULT 0
    )
  ''');
  }

  Future<void> _createLegacyProfileTable(DatabaseExecutor executor) async {
    await executor.execute('''
    CREATE TABLE IF NOT EXISTS ${ProfileTable.name} (
      ${ProfileTable.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${ProfileTable.userName} TEXT NOT NULL,
      ${ProfileTable.quote} TEXT NOT NULL DEFAULT '',
      ${ProfileTable.avatarFile} TEXT
    )
  ''');
  }

  Future<void> _createProfileTable(DatabaseExecutor executor) async {
    await executor.execute('''
    CREATE TABLE IF NOT EXISTS ${ProfileTable.name} (
      ${ProfileTable.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${ProfileTable.userId} TEXT UNIQUE NOT NULL,
      ${ProfileTable.userName} TEXT NOT NULL,
      ${ProfileTable.quote} TEXT NOT NULL DEFAULT '',
      ${ProfileTable.avatarFile} TEXT,
      ${ProfileTable.avatarStoragePath} TEXT,
      ${ProfileTable.email} TEXT,
      ${ProfileTable.isGuest} INTEGER NOT NULL DEFAULT 1,
      ${ProfileTable.updatedAt} INTEGER
    )
  ''');
  }

  Future<void> _createIndexes(DatabaseExecutor executor) async {
    await executor.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_id ON ${TasksTable.name}(${TasksTable.userId})',
    );
    await executor.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_updated ON ${TasksTable.name}(${TasksTable.userId}, ${TasksTable.updatedAt})',
    );
    await executor.execute(
      'CREATE INDEX IF NOT EXISTS idx_occurrences_parent ON ${TaskOccurrencesTable.name}(${TaskOccurrencesTable.parentTaskId})',
    );
    await executor.execute(
      'CREATE INDEX IF NOT EXISTS idx_occurrences_user ON ${TaskOccurrencesTable.name}(${TaskOccurrencesTable.userId})',
    );
    await executor.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_occurrences_parent_date ON ${TaskOccurrencesTable.name}(${TaskOccurrencesTable.parentTaskId}, ${TaskOccurrencesTable.occurrenceDate})',
    );
  }
}
