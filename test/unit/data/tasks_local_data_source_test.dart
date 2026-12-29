import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/data/datasources/local/task_occurrences_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/tasks_local_data_source_impl.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/data/services/database_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late DatabaseService db;
  late TasksLocalDataSourceImpl tasks;
  late TaskOccurrencesLocalDataSourceImpl occurrences;

  const userId = 'user_1';
  final t0 = DateTime(2025, 1, 10, 9);

  TaskModel task(String id) => TaskModel(
    id: id,
    userId: userId,
    title: 'Task $id',
    createdAt: t0,
    updatedAt: t0,
  );

  TaskOccurrenceModel occurrence(String id, {DateTime? completedAt}) =>
      TaskOccurrenceModel(
        id: id,
        parentTaskId: 'p1',
        userId: userId,
        occurrenceDate: DateTime(2025, 1, 11),
        updatedAt: t0,
        completedAt: completedAt,
      );

  setUp(() async {
    db = DatabaseService(path: inMemoryDatabasePath);
    tasks = TasksLocalDataSourceImpl(db);
    occurrences = TaskOccurrencesLocalDataSourceImpl(db);
    await tasks.insertTask(task('p1'));
  });

  tearDown(() async => db.close());

  test('updateTask does not resurrect a deleted task', () async {
    await tasks.deleteTask('p1', userId, t0);

    final updated = await tasks.updateTask(task('p1'));

    expect(updated, false);
    expect(await tasks.getTaskById('p1', userId), isNull);
  });

  test('saving an occurrence for an existing day is never lost', () async {
    await occurrences.saveOccurrence(occurrence('a'));
    await occurrences.saveOccurrence(occurrence('b', completedAt: t0));

    final rows = await occurrences.getOccurrences('p1', userId);

    expect(rows.length, 1);
    expect(rows.single.completedAt, isNotNull);
    expect(rows.single.id, 'b');
  });
}
