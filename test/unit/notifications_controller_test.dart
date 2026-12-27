import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/app_settings.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';

import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/settings_repository.dart';
import 'package:tasky/domain/usecases/notifications/request_notification_permission.dart';
import 'package:tasky/domain/usecases/notifications/get_notification_permission.dart';
import 'package:tasky/domain/usecases/settings/get_settings.dart';
import 'package:tasky/domain/usecases/settings/save_settings.dart';
import 'package:tasky/presentation/controllers/notifications_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/screens/notifications/models/notifications_state.dart';

class _SettingsRepository implements SettingsRepository {
  _SettingsRepository(this.settings);

  AppSettings settings;
  bool failSave = false;

  @override
  Future<Result<AppSettings>> getSettings() async => Ok(settings);

  @override
  Future<Result<void>> saveSettings(AppSettings settings) async {
    if (failSave) return const Err(StorageFailure());
    this.settings = settings;
    return const Ok(null);
  }
}

class _NotificationRepository implements NotificationRepository {
  @override
  Stream<String> get notificationTaskIds => const Stream<String>.empty();
  Result<bool> permissionResult = const Ok(true);
  Result<bool> permissionStatus = const Ok(true);

  @override
  Future<Result<bool>> requestPermission() async => permissionResult;

  @override
  Future<Result<bool>> areNotificationsAllowed() async => permissionStatus;

  @override
  Future<Result<void>> cancelReminder(String taskId) async => const Ok(null);

  @override
  Future<Result<void>> rescheduleAllReminders(List<ReminderPlan> plans) async =>
      const Ok(null);
}

void main() {
  late _SettingsRepository settingsRepository;
  late _NotificationRepository notificationRepository;
  late SettingsController settingsController;
  late NotificationsController controller;

  Future<void> createController({required AppSettings settings}) async {
    settingsRepository = _SettingsRepository(settings);
    settingsController = SettingsController(
      getSettings: GetSettings(settingsRepository),
      saveSettings: SaveSettings(settingsRepository),
    );
    await settingsController.loadSettings();

    notificationRepository = _NotificationRepository();
    controller = NotificationsController(
      settingsController: settingsController,
      requestPermission: RequestNotificationPermission(notificationRepository),
      getPermission: GetNotificationPermission(notificationRepository),
    );
  }

  tearDown(() {
    controller.dispose();
    settingsController.dispose();
  });

  test(
    'granted permission is saved before reminders are shown as enabled',
    () async {
      await createController(
        settings: const AppSettings(notificationsEnabled: false),
      );

      await controller.allow();

      expect(settingsController.notificationsEnabled, isTrue);
      expect(controller.state, NotificationsState.allowed);
      expect(controller.isBusy, isFalse);
    },
  );

  test(
    'OS denial is reflected without changing the in-app preference',
    () async {
      await createController(
        settings: const AppSettings(notificationsEnabled: true),
      );
      await controller.refreshPermissionStatus();
      notificationRepository.permissionStatus = const Ok(false);

      await controller.refreshPermissionStatus();

      expect(controller.state, NotificationsState.disabled);
      expect(settingsController.notificationsEnabled, isTrue);
    },
  );

  test('OS grant does not override a disabled in-app preference', () async {
    await createController(
      settings: const AppSettings(notificationsEnabled: false),
    );

    await controller.refreshPermissionStatus();

    expect(controller.state, NotificationsState.disabled);
    expect(settingsController.notificationsEnabled, isFalse);
  });

  test(
    'permission request failure preserves settings and clears busy state',
    () async {
      await createController(
        settings: const AppSettings(notificationsEnabled: true),
      );
      notificationRepository.permissionResult = const Err(StorageFailure());

      await controller.allow();

      expect(controller.errorMessage, isNotNull);
      expect(controller.isBusy, isFalse);
      expect(settingsController.notificationsEnabled, isTrue);
    },
  );

  test('denied permission leaves the in-app preference unchanged', () async {
    await createController(
      settings: const AppSettings(notificationsEnabled: true),
    );
    notificationRepository.permissionResult = const Ok(false);

    await controller.allow();

    expect(controller.state, NotificationsState.disabled);
    expect(controller.errorMessage, isNull);
    expect(controller.isBusy, isFalse);
    expect(settingsController.notificationsEnabled, isTrue);
  });
}
