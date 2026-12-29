import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/domain/repositories/onboarding_repository.dart';
import 'package:tasky/domain/repositories/settings_repository.dart';
import 'package:tasky/domain/repositories/profile_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';
import 'package:tasky/domain/repositories/avatar_repository.dart';
import 'package:tasky/domain/usecases/onboarding/get_onboarding_status.dart';
import 'package:tasky/domain/usecases/settings/get_settings.dart';
import 'package:tasky/domain/usecases/settings/save_settings.dart';
import 'package:tasky/domain/usecases/profile/get_profile.dart';
import 'package:tasky/domain/usecases/profile/save_profile.dart';
import 'package:tasky/domain/usecases/profile/clear_user_data.dart';
import 'package:tasky/domain/usecases/profile/delete_avatar_usecase.dart';
import 'package:tasky/domain/usecases/tasks/add_task.dart';
import 'package:tasky/domain/usecases/tasks/update_task.dart';
import 'package:tasky/domain/usecases/tasks/delete_task.dart';
import 'package:tasky/domain/usecases/tasks/toggle_task_done.dart';
import 'package:tasky/domain/usecases/tasks/filter_and_sort_tasks.dart';
import 'package:tasky/domain/usecases/tasks/get_task_stats.dart';
import 'package:tasky/domain/usecases/tasks/restore_task.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/controllers/splash_controller.dart';
import 'package:tasky/presentation/screens/splash/splash_destination.dart';
import 'package:tasky/domain/entities/user_profile.dart';
import 'package:tasky/domain/entities/app_settings.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_occurrence.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/entities/auth_result.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';
import 'package:tasky/domain/repositories/user_data_repository.dart';
import 'package:tasky/domain/usecases/auth/get_current_user.dart';
import 'package:tasky/domain/usecases/tasks/get_task_instances.dart';
import 'package:tasky/domain/usecases/tasks/complete_task_occurrence.dart';
import 'package:tasky/domain/usecases/tasks/group_tasks_by_due_date.dart';
import 'package:tasky/core/enums/async_status.dart';

class FakeOnboardingRepo implements OnboardingRepository {
  Result<bool> result = const Ok(true);

  @override
  Result<bool> isCompleted() => result;

  @override
  Future<Result<void>> setCompleted() async => const Ok(null);
}

class FakeSettingsRepo implements SettingsRepository {
  @override
  Future<Result<AppSettings>> getSettings() async => const Ok(AppSettings());

  @override
  Future<Result<bool>> saveSettings(AppSettings settings) async =>
      const Ok(true);
}

class FakeProfileRepo implements ProfileRepository {
  @override
  Future<Result<UserProfile?>> getProfile(String userId) async =>
      const Ok(null);
  @override
  Future<Result<void>> saveProfile(UserProfile profile) async => const Ok(null);
  @override
  Future<Result<void>> clearProfile(String userId) async => const Ok(null);
}

class FakeTasksRepo implements TasksRepository {
  @override
  Future<Result<List<Task>>> getTasks(String userId) async => const Ok([]);
  @override
  Stream<Result<List<Task>>> watchTasks(String userId) => const Stream.empty();
  @override
  Future<Result<Task?>> getTaskById(String id, String userId) async =>
      const Ok(null);
  @override
  Future<Result<void>> addTask(Task task) async => const Ok(null);
  @override
  Future<Result<void>> updateTask(Task task) async => const Ok(null);
  @override
  Future<Result<void>> deleteTask(
    String id,
    String userId,
    DateTime deletedAt,
  ) async => const Ok(null);
  @override
  Future<Result<void>> restoreTask(
    String id,
    String userId,
    DateTime restoredAt,
  ) async => const Ok(null);
  @override
  Future<Result<List<TaskOccurrence>>> getOccurrences(
    String parentTaskId,
    String userId,
  ) async => const Ok([]);
  @override
  Future<Result<List<TaskOccurrence>>> getUserOccurrences(
    String userId,
  ) async => const Ok([]);
  @override
  Future<Result<void>> saveOccurrence(TaskOccurrence occurrence) async =>
      const Ok(null);
}

class FakeAuthRepo implements AuthRepository {
  final user = User(id: 'guest', isGuest: true, createdAt: DateTime(2025));
  @override
  Future<Result<User?>> getCurrentUser() async => Ok(user);
  @override
  Stream<Result<User?>> watchAuthState() => const Stream.empty();
  @override
  Future<Result<User>> signInAsGuest() async => Ok(user);
  @override
  Future<Result<AuthResult>> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) => throw UnimplementedError();
  @override
  Future<Result<AuthResult>> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) => throw UnimplementedError();
  @override
  Future<Result<AuthResult>> convertGuestToAccount({
    required String email,
    required String password,
  }) => throw UnimplementedError();
  @override
  Future<Result<void>> signOut({bool everywhere = false}) async =>
      const Ok(null);
  @override
  Future<Result<void>> requestPasswordReset(String email) async =>
      const Ok(null);
  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async => const Ok(null);
  @override
  Future<Result<void>> deleteAccount() async => const Ok(null);
}

class FakeUserDataRepo implements UserDataRepository {
  @override
  Future<Result<void>> clearAllUserData(String userId) async => const Ok(null);
}

class FakeAvatarRepo implements AvatarRepository {
  @override
  Future<Result<String>> saveAvatar(String sourcePath) async => const Ok('');
  @override
  Future<Result<void>> deleteAvatar(String path) async => const Ok(null);
}

class FakeIdGenerator implements IdGenerator {
  @override
  String generate() => '1';
}

class FakeSettingsController extends SettingsController {
  FakeSettingsController()
    : super(
        getSettings: GetSettings(FakeSettingsRepo()),
        saveSettings: SaveSettings(FakeSettingsRepo()),
      );
}

class FakeProfileController extends ProfileController {
  FakeProfileController({this.userProfile})
    : super(
        getProfile: GetProfile(FakeProfileRepo()),
        getCurrentUser: GetCurrentUser(FakeAuthRepo()),
        saveProfile: SaveProfile(
          FakeProfileRepo(),
          DeleteAvatarUseCase(FakeAvatarRepo()),
        ),
        clearUserData: ClearUserData(FakeUserDataRepo()),
      );

  final UserProfile? userProfile;

  @override
  UserProfile? get profile => userProfile;

  @override
  String? get activeUserId => 'guest';

  @override
  AsyncStatus get loadStatus => AsyncStatus.success;

  @override
  Future<void> loadProfile() async {}
}

class FakeTasksController extends TasksController {
  FakeTasksController()
    : super(
        getCurrentUser: GetCurrentUser(FakeAuthRepo()),
        getTaskInstances: GetTaskInstances(repository: FakeTasksRepo()),
        addTask: AddTask(
          repository: FakeTasksRepo(),
          idGenerator: FakeIdGenerator(),
          clock: DateTime.now,
        ),
        updateTask: UpdateTask(
          repository: FakeTasksRepo(),
          clock: DateTime.now,
        ),
        deleteTask: DeleteTask(FakeTasksRepo(), clock: DateTime.now),
        toggleTaskDone: ToggleTaskDone(
          repository: FakeTasksRepo(),
          clock: DateTime.now,
        ),
        completeTaskOccurrence: CompleteTaskOccurrence(
          repository: FakeTasksRepo(),
          idGenerator: FakeIdGenerator(),
          clock: DateTime.now,
        ),
        filterAndSortTasks: const FilterAndSortTasks(),
        getTaskStats: const GetTaskStats(),
        restoreTask: RestoreTask(FakeTasksRepo(), clock: DateTime.now),
        groupTasksByDueDate: const GroupTasksByDueDate(),
        clock: DateTime.now,
      );

  @override
  Future<void> loadTasks({String? userId}) async {}
}

void main() {
  group('SplashController destination logic', () {
    test('returns onboarding when onboarding is not completed', () async {
      final repo = FakeOnboardingRepo()..result = const Ok(false);
      final splash = SplashController(
        settingsController: FakeSettingsController(),
        profileController: FakeProfileController(),
        tasksController: FakeTasksController(),
        getOnboardingStatus: GetOnboardingStatus(repo),
      );

      final dest = await splash.resolveDestination();
      expect(dest, SplashDestination.onboarding);
    });

    test(
      'reports an unreadable onboarding flag as a startup failure',
      () async {
        final repo = FakeOnboardingRepo()..result = Err(StorageFailure());
        final splash = SplashController(
          settingsController: FakeSettingsController(),
          profileController: FakeProfileController(),
          tasksController: FakeTasksController(),
          getOnboardingStatus: GetOnboardingStatus(repo),
        );

        await expectLater(splash.resolveDestination(), throwsStateError);
      },
    );

    test(
      'returns welcome when onboarding completed but profile is null',
      () async {
        final repo = FakeOnboardingRepo()..result = const Ok(true);
        final splash = SplashController(
          settingsController: FakeSettingsController(),
          profileController: FakeProfileController(userProfile: null),
          tasksController: FakeTasksController(),
          getOnboardingStatus: GetOnboardingStatus(repo),
        );

        final dest = await splash.resolveDestination();
        expect(dest, SplashDestination.welcome);
      },
    );

    test('returns main when onboarding completed and profile exists', () async {
      final repo = FakeOnboardingRepo()..result = const Ok(true);
      final splash = SplashController(
        settingsController: FakeSettingsController(),
        profileController: FakeProfileController(
          userProfile: const UserProfile(userId: 'guest', name: 'Test'),
        ),
        tasksController: FakeTasksController(),
        getOnboardingStatus: GetOnboardingStatus(repo),
      );

      final dest = await splash.resolveDestination();
      expect(dest, SplashDestination.main);
    });
  });
}
