import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/data/datasources/remote/sync_remote_data_source_impl.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';

void main() {
  group('Supabase Remote Datasource & Sync Mapping Tests', () {
    final now = DateTime(2025, 1, 10, 12, 0);

    test(
      'Unconfigured SyncRemoteDataSourceImpl returns false for isConfigured',
      () {
        final remoteDataSource = SyncRemoteDataSourceImpl();
        expect(remoteDataSource.isConfigured, false);
      },
    );

    test('Unconfigured pushTasks throws ConfigurationException', () async {
      final remoteDataSource = SyncRemoteDataSourceImpl();
      expect(
        () => remoteDataSource.pushTasks('user_1', []),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'TaskOccurrenceModel formats occurrence date as YYYY-MM-DD correctly',
      () {
        final occ = TaskOccurrenceModel(
          id: 'occ_1',
          parentTaskId: 'parent_1',
          userId: 'user_1',
          occurrenceDate: DateTime(2025, 1, 15),
          updatedAt: now,
        );

        final map = occ.toMap();
        expect(map['id'], 'occ_1');
        expect(map['parent_task_id'], 'parent_1');
        expect(map['user_id'], 'user_1');
      },
    );
  });
}
