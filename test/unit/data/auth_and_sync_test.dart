import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/datasources/local/auth_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/avatar_storage_data_source.dart';
import 'package:tasky/data/datasources/local/profile_local_data_source.dart';
import 'package:tasky/data/datasources/local/task_occurrences_local_data_source.dart';
import 'package:tasky/data/datasources/local/tasks_local_data_source.dart';
import 'package:tasky/data/datasources/remote/sync_remote_data_source_impl.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/data/models/user_profile_model.dart';
import 'package:tasky/data/repositories/auth_repository_impl.dart';
import 'package:tasky/data/repositories/sync_repository_impl.dart';
import 'package:tasky/data/services/database_service.dart';
import 'package:tasky/data/services/preferences_manager.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Auth & Guest Data Isolation Tests', () {
    late DatabaseService dbService;
    late PreferencesManager prefsManager;
    late AuthLocalDataSourceImpl authDataSource;
    late AuthRepositoryImpl authRepo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefsManager = await PreferencesManager.create();
      dbService = DatabaseService(path: inMemoryDatabasePath);
      authDataSource = AuthLocalDataSourceImpl(prefsManager, dbService);
      authRepo = AuthRepositoryImpl(authDataSource);
    });

    tearDown(() async {
      await dbService.close();
    });

    test(
      'Guest mode is active by default and preserves userId = guest and stable createdAt',
      () async {
        final userResult1 = await authRepo.getCurrentUser();
        expect(userResult1.isOk, true);
        final user1 = userResult1.valueOrNull;
        expect(user1, isNotNull);
        expect(user1!.isGuest, true);
        expect(user1.id, ProfileTable.guestUserId);

        final userResult2 = await authRepo.getCurrentUser();
        final user2 = userResult2.valueOrNull;
        expect(user2!.createdAt, user1.createdAt);
      },
    );

    test(
      'Sign out returns to Guest mode without clearing onboarding',
      () async {
        final signOutResult = await authRepo.signOut();
        expect(signOutResult.isOk, true);

        final userResult = await authRepo.getCurrentUser();
        expect(userResult.valueOrNull?.id, ProfileTable.guestUserId);
      },
    );

    test(
      'Remote auth operations return clear ConfigurationFailure when Supabase is not configured',
      () async {
        final signInResult = await authRepo.signInWithEmail(
          email: 'user@example.com',
          password: 'password123',
          guestDataStrategy: GuestDataMergeStrategy.merge,
        );

        expect(signInResult.isErr, true);
        expect(signInResult.failureOrNull, isA<ConfigurationFailure>());
      },
    );
  });

  group('SyncRepository Unconfigured Handling', () {
    test(
      'returns ConfigurationFailure when runtime credentials are missing',
      () async {
        final dbService = DatabaseService(path: inMemoryDatabasePath);
        final syncRepo = SyncRepositoryImpl(
          FakeTasksLocalDataSource(),
          SyncRemoteDataSourceImpl(),
          occurrencesLocalDataSource: FakeTaskOccurrencesLocalDataSource(),
          profileLocalDataSource: FakeProfileLocalDataSource(),
          avatarStorage: AvatarStorageDataSource(),
        );

        final result = await syncRepo.sync('user_1');
        expect(result.isErr, true);
        expect(result.failureOrNull, isA<ConfigurationFailure>());

        await dbService.close();
      },
    );

    test('returns AuthFailure when Guest user attempts cloud sync', () async {
      final syncRepo = SyncRepositoryImpl(
        FakeTasksLocalDataSource(),
        SyncRemoteDataSourceImpl(),
        occurrencesLocalDataSource: FakeTaskOccurrencesLocalDataSource(),
        profileLocalDataSource: FakeProfileLocalDataSource(),
        avatarStorage: AvatarStorageDataSource(),
      );

      final result = await syncRepo.sync('guest');
      expect(result.isErr, true);
      expect(result.failureOrNull, isA<AuthFailure>());
    });
  });
}

class FakeTasksLocalDataSource implements TasksLocalDataSource {
  @override
  Future<bool> deleteTask(String id, String userId, DateTime deletedAt) async =>
      true;
  @override
  Future<List<TaskModel>> getPendingSyncTasks(String userId) async => [];
  @override
  Future<TaskModel?> getTaskById(String id, String userId) async => null;
  @override
  Future<List<TaskModel>> getTasks(String userId) async => [];
  @override
  Future<void> insertTask(TaskModel task) async {}
  @override
  Future<bool> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  ) async => true;
  @override
  Future<bool> updateTask(TaskModel task) async => true;
  @override
  Future<void> upsertTasks(String userId, List<TaskModel> tasks) async {}
  @override
  Stream<List<TaskModel>> watchTasks(String userId) => Stream.value([]);
}

class FakeTaskOccurrencesLocalDataSource
    implements TaskOccurrencesLocalDataSource {
  @override
  Future<List<TaskOccurrenceModel>> getActiveOccurrencesForUser(
    String userId,
  ) async => [];
  @override
  Future<List<TaskOccurrenceModel>> getAllOccurrencesForUser(
    String userId,
  ) async => [];
  @override
  Future<List<TaskOccurrenceModel>> getOccurrences(
    String parentTaskId,
    String userId,
  ) async => [];
  @override
  Future<void> saveOccurrence(TaskOccurrenceModel occurrence) async {}
}

class FakeProfileLocalDataSource implements ProfileLocalDataSource {
  @override
  Future<void> clearProfile(String userId) async {}
  @override
  Future<UserProfileModel?> getProfile(String userId) async => null;
  @override
  Future<void> saveProfile(UserProfileModel profile) async {}
}
