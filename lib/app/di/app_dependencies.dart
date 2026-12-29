import 'package:tasky/core/services/uuid_id_generator.dart';
import 'package:tasky/data/datasources/local/auth_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/avatar_storage_data_source.dart';
import 'package:tasky/data/datasources/local/notification_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/onboarding_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/profile_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/settings_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/task_occurrences_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/tasks_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/user_data_local_data_source_impl.dart';
import 'package:tasky/data/datasources/remote/auth_remote_data_source_impl.dart';
import 'package:tasky/data/datasources/remote/sync_remote_data_source_impl.dart';
import 'package:tasky/data/repositories/auth_repository_impl.dart';
import 'package:tasky/data/repositories/avatar_repository_impl.dart';
import 'package:tasky/data/repositories/notification_repository_impl.dart';
import 'package:tasky/data/repositories/onboarding_repository_impl.dart';
import 'package:tasky/data/repositories/profile_repository_impl.dart';
import 'package:tasky/data/repositories/settings_repository_impl.dart';
import 'package:tasky/data/repositories/sync_repository_impl.dart';
import 'package:tasky/data/repositories/tasks_repository_impl.dart';
import 'package:tasky/data/repositories/user_data_repository_impl.dart';
import 'package:tasky/data/services/database_service.dart';
import 'package:tasky/data/services/preferences_manager.dart';
import 'package:tasky/data/services/supabase_service.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';
import 'package:tasky/domain/repositories/sync_repository.dart';
import 'package:tasky/domain/usecases/onboarding/complete_onboarding.dart';
import 'package:tasky/domain/usecases/auth/delete_account.dart';
import 'package:tasky/domain/usecases/auth/get_current_user.dart';
import 'package:tasky/domain/usecases/auth/request_password_reset.dart';
import 'package:tasky/domain/usecases/auth/reset_password.dart';
import 'package:tasky/domain/usecases/auth/sign_in_with_email.dart';
import 'package:tasky/domain/usecases/auth/sign_out.dart';
import 'package:tasky/domain/usecases/auth/sign_up_with_email.dart';
import 'package:tasky/domain/usecases/auth/watch_auth_state.dart';
import 'package:tasky/domain/usecases/notifications/request_notification_permission.dart';
import 'package:tasky/domain/usecases/notifications/get_notification_permission.dart';
import 'package:tasky/domain/usecases/sync/sync_tasks.dart';
import 'package:tasky/domain/usecases/sync/watch_sync_status.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/domain/usecases/onboarding/get_onboarding_status.dart';
import 'package:tasky/domain/usecases/profile/clear_user_data.dart';
import 'package:tasky/domain/usecases/profile/delete_avatar_usecase.dart';
import 'package:tasky/domain/usecases/profile/get_profile.dart';
import 'package:tasky/domain/usecases/profile/save_avatar_usecase.dart';
import 'package:tasky/domain/usecases/profile/save_profile.dart';
import 'package:tasky/domain/usecases/settings/get_settings.dart';
import 'package:tasky/domain/usecases/settings/save_settings.dart';
import 'package:tasky/domain/usecases/notifications/refresh_task_reminder.dart';
import 'package:tasky/domain/usecases/notifications/reschedule_all_reminders.dart';
import 'package:tasky/domain/usecases/tasks/add_task.dart';
import 'package:tasky/domain/usecases/tasks/delete_task.dart';
import 'package:tasky/domain/usecases/tasks/filter_and_sort_tasks.dart';
import 'package:tasky/domain/usecases/tasks/complete_task_occurrence.dart';
import 'package:tasky/domain/usecases/tasks/get_task_instances.dart';
import 'package:tasky/domain/usecases/tasks/get_tasks.dart';
import 'package:tasky/domain/usecases/tasks/group_tasks_by_due_date.dart';
import 'package:tasky/domain/usecases/tasks/get_task_stats.dart';
import 'package:tasky/domain/usecases/tasks/restore_task.dart';
import 'package:tasky/domain/usecases/tasks/toggle_task_done.dart';
import 'package:tasky/domain/usecases/tasks/update_task.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

class AppDependencies {
  const AppDependencies({
    required this.getOnboardingStatus,
    required this.completeOnboarding,
    required this.saveAvatarUseCase,
    required this.deleteAvatarUseCase,
    required this.authRepository,
    required this.syncRepository,
    required this.tasksController,
    required this.profileController,
    required this.requestNotificationPermission,
    required this.notificationTaskIds,
    required this.getNotificationPermission,
    required this.settingsController,
    required this.authController,
    required this.syncController,
  });

  final GetOnboardingStatus getOnboardingStatus;
  final CompleteOnboarding completeOnboarding;

  final SaveAvatarUseCase saveAvatarUseCase;
  final DeleteAvatarUseCase deleteAvatarUseCase;

  final AuthRepository authRepository;
  final SyncRepository syncRepository;

  final TasksController tasksController;
  final ProfileController profileController;
  final RequestNotificationPermission requestNotificationPermission;
  final Stream<String> notificationTaskIds;
  final GetNotificationPermission getNotificationPermission;
  final SettingsController settingsController;
  final AuthController authController;
  final SyncController syncController;

  static Future<AppDependencies> create() async {
    // External dependencies
    final preferencesManager = await PreferencesManager.create();
    final database = DatabaseService();
    final supabaseService = SupabaseService();
    await supabaseService.initialize();

    // Data sources
    final avatarStorage = AvatarStorageDataSource();

    final onboardingDataSource = OnboardingLocalDataSourceImpl(
      preferencesManager,
    );

    final tasksDataSource = TasksLocalDataSourceImpl(database);

    final occurrencesDataSource = TaskOccurrencesLocalDataSourceImpl(database);

    final profileDataSource = ProfileLocalDataSourceImpl(
      database,
      avatarStorage,
    );

    final userDataDataSource = UserDataLocalDataSourceImpl(
      database,
      avatarStorage,
    );

    final authRemoteDataSource = AuthRemoteDataSourceImpl(supabaseService);
    final syncRemoteDataSource = SyncRemoteDataSourceImpl(supabaseService);

    final authDataSource = AuthLocalDataSourceImpl(
      preferencesManager,
      database,
      authRemoteDataSource,
    );

    final settingsDataSource = SettingsLocalDataSourceImpl(preferencesManager);

    final notificationDataSource = NotificationLocalDataSourceImpl(
      settings: settingsDataSource,
    );

    // Repositories
    final avatarRepository = AvatarRepositoryImpl(
      storageService: avatarStorage,
    );

    final onboardingRepository = OnboardingRepositoryImpl(onboardingDataSource);

    final tasksRepository = TasksRepositoryImpl(
      tasksDataSource,
      occurrencesDataSource,
    );

    final profileRepository = ProfileRepositoryImpl(profileDataSource);

    final userDataRepository = UserDataRepositoryImpl(userDataDataSource);

    final authRepository = AuthRepositoryImpl(authDataSource);

    final notificationRepository = NotificationRepositoryImpl(
      notificationDataSource,
    );

    final syncRepository = SyncRepositoryImpl(
      tasksDataSource,
      syncRemoteDataSource,
      occurrencesLocalDataSource: occurrencesDataSource,
      profileLocalDataSource: profileDataSource,
      avatarStorage: avatarStorage,
    );

    final refreshTaskReminder = RefreshTaskReminder(
      tasksRepository: tasksRepository,
      notificationRepository: notificationRepository,
      clock: DateTime.now,
    );
    final rescheduleAllReminders = RescheduleAllReminders(
      refreshTaskReminder: refreshTaskReminder,
    );

    final settingsRepository = SettingsRepositoryImpl(settingsDataSource);

    // Avatar use cases
    final saveAvatarUseCase = SaveAvatarUseCase(avatarRepository);
    final deleteAvatarUseCase = DeleteAvatarUseCase(avatarRepository);

    // Tasks controller
    final tasksController = TasksController(
      getCurrentUser: GetCurrentUser(authRepository),
      getTaskInstances: GetTaskInstances(repository: tasksRepository),
      getTasks: GetTasks(tasksRepository),
      rescheduleAllReminders: rescheduleAllReminders,
      addTask: AddTask(
        repository: tasksRepository,
        idGenerator: const UuidIdGenerator(),
        clock: DateTime.now,
        refreshReminder: refreshTaskReminder,
      ),
      updateTask: UpdateTask(
        repository: tasksRepository,
        clock: DateTime.now,
        refreshReminder: refreshTaskReminder,
      ),
      deleteTask: DeleteTask(
        tasksRepository,
        clock: DateTime.now,
        refreshReminder: refreshTaskReminder,
      ),
      toggleTaskDone: ToggleTaskDone(
        repository: tasksRepository,
        clock: DateTime.now,
        refreshReminder: refreshTaskReminder,
      ),
      completeTaskOccurrence: CompleteTaskOccurrence(
        repository: tasksRepository,
        idGenerator: const UuidIdGenerator(),
        clock: DateTime.now,
        refreshReminder: refreshTaskReminder,
      ),
      filterAndSortTasks: const FilterAndSortTasks(),
      groupTasksByDueDate: const GroupTasksByDueDate(),
      getTaskStats: const GetTaskStats(),
      restoreTask: RestoreTask(
        tasksRepository,
        clock: DateTime.now,
        refreshReminder: refreshTaskReminder,
      ),
    );

    // Profile controller
    final profileController = ProfileController(
      getCurrentUser: GetCurrentUser(authRepository),
      getProfile: GetProfile(profileRepository),
      saveProfile: SaveProfile(
        profileRepository,
        deleteAvatarUseCase,
        clock: DateTime.now,
      ),
      clearUserData: ClearUserData(userDataRepository),
    );

    // Settings controller
    final settingsController = SettingsController(
      getSettings: GetSettings(settingsRepository),
      saveSettings: SaveSettings(settingsRepository),
    );

    // Session and sync controllers
    final authController = AuthController(
      watchAuthState: WatchAuthState(authRepository),
      signInWithEmail: SignInWithEmail(authRepository),
      signUpWithEmail: SignUpWithEmail(authRepository),
      signOut: SignOut(authRepository),
      requestPasswordReset: RequestPasswordReset(authRepository),
      resetPassword: ResetPassword(authRepository),
      deleteAccount: DeleteAccount(authRepository),
      profileController: profileController,
      tasksController: tasksController,
    );

    final syncController = SyncController(
      syncTasks: SyncTasks(syncRepository),
      watchSyncStatus: WatchSyncStatus(syncRepository),
      authController: authController,
      settingsController: settingsController,
      tasksController: tasksController,
    );

    return AppDependencies(
      getOnboardingStatus: GetOnboardingStatus(onboardingRepository),
      completeOnboarding: CompleteOnboarding(onboardingRepository),
      saveAvatarUseCase: saveAvatarUseCase,
      deleteAvatarUseCase: deleteAvatarUseCase,
      authRepository: authRepository,
      syncRepository: syncRepository,
      tasksController: tasksController,
      profileController: profileController,
      requestNotificationPermission: RequestNotificationPermission(
        notificationRepository,
      ),
      notificationTaskIds: notificationRepository.notificationTaskIds,
      getNotificationPermission: GetNotificationPermission(
        notificationRepository,
      ),
      settingsController: settingsController,
      authController: authController,
      syncController: syncController,
    );
  }
}
