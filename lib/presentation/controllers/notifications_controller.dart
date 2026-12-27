import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:tasky/core/services/app_resume_signal.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/domain/usecases/notifications/request_notification_permission.dart';
import 'package:tasky/domain/usecases/notifications/get_notification_permission.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/screens/notifications/models/notifications_state.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

/// Drives the notifications screen: asking for permission and switching
/// task reminders on or off.
class NotificationsController extends ChangeNotifier with ErrorMessageMixin {
  NotificationsController({
    required SettingsController settingsController,
    required RequestNotificationPermission requestPermission,
    required GetNotificationPermission getPermission,
    TasksController? tasksController,
  }) : _settingsController = settingsController,
       _requestPermission = requestPermission,
       _getPermission = getPermission,
       _tasksController = tasksController,
       _state = NotificationsState.notRequested {
    _resumeSubscription = AppResumeSignal.events.listen((_) {
      refreshPermissionStatus();
    });
    refreshPermissionStatus();
  }

  final SettingsController _settingsController;
  final RequestNotificationPermission _requestPermission;
  final GetNotificationPermission _getPermission;
  final TasksController? _tasksController;

  NotificationsState _state;
  bool _isBusy = false;
  bool _disposed = false;
  Future<void>? _permissionRefresh;
  late final StreamSubscription<void> _resumeSubscription;

  NotificationsState get state => _state;
  bool get isBusy => _isBusy;

  /// Refreshes OS permission independently from the in-app preference.
  Future<void> refreshPermissionStatus() {
    if (_disposed) return Future.value();
    return _permissionRefresh ??= _readPermission().whenComplete(() {
      _permissionRefresh = null;
    });
  }

  Future<void> _readPermission() async {
    try {
      final result = await _getPermission();
      if (_disposed) return;
      if (result.isErr) {
        debugPrint(
          'Notification permission check failed: ${result.failureOrNull}',
        );
        _state = NotificationsState.notRequested;
      } else if (result.valueOrNull == true &&
          _settingsController.notificationsEnabled) {
        _state = NotificationsState.allowed;
      } else {
        _state = NotificationsState.disabled;
      }
      notifyListeners();
    } catch (error) {
      if (_disposed) return;
      debugPrint('Notification permission check threw: $error');
      _state = NotificationsState.notRequested;
      notifyListeners();
    }
  }

  /// Asks the system for permission and turns reminders on when granted.
  Future<void> allow() async {
    if (_disposed || _isBusy) return;

    _setBusy(true);
    clearError();

    try {
      final result = await _requestPermission();
      if (_disposed) return;

      if (result.isErr) {
        debugPrint(
          'Notification permission request failed: ${result.failureOrNull}',
        );
        errorMessage = UiMessage.couldNotRequestNotifications;
        return;
      }

      final granted = result.valueOrNull == true;

      if (granted) {
        final saved = await _settingsController.changeNotificationsEnabled(
          true,
        );
        if (_disposed) return;

        if (saved) {
          _state = NotificationsState.allowed;
          await _tasksController?.refreshReminders();
        } else {
          errorMessage = UiMessage.couldNotSaveChoice;
        }
      } else {
        _state = NotificationsState.disabled;
        await _tasksController?.refreshReminders();
      }
    } catch (error) {
      debugPrint('Notification permission request threw: $error');
      errorMessage = UiMessage.somethingWentWrong;
    } finally {
      _setBusy(false);
    }
  }

  /// Stops scheduling task reminders.
  Future<void> turnOff() async {
    if (_disposed || _isBusy) return;

    _setBusy(true);
    clearError();
    try {
      final saved = await _settingsController.changeNotificationsEnabled(false);
      if (_disposed) return;

      if (saved) {
        _state = NotificationsState.disabled;
        await _tasksController?.refreshReminders();
      } else {
        errorMessage = UiMessage.couldNotSaveChoice;
      }
    } catch (error) {
      debugPrint('Disabling notifications threw: $error');
      if (!_disposed) {
        errorMessage = UiMessage.somethingWentWrong;
      }
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    if (_disposed) return;
    _isBusy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _resumeSubscription.cancel();
    disposeErrorMessages();
    super.dispose();
  }
}
