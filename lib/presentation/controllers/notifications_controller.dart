import 'package:flutter/foundation.dart';
import 'package:tasky/domain/usecases/notifications/request_notification_permission.dart';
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
    TasksController? tasksController,
  }) : _settingsController = settingsController,
       _requestPermission = requestPermission,
       _tasksController = tasksController,
       _state = settingsController.notificationsEnabled
           ? NotificationsState.notRequested
           : NotificationsState.disabled;

  final SettingsController _settingsController;
  final RequestNotificationPermission _requestPermission;
  final TasksController? _tasksController;

  NotificationsState _state;
  bool _isBusy = false;
  bool _disposed = false;

  NotificationsState get state => _state;
  bool get isBusy => _isBusy;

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
        errorMessage = 'Could not request notification permission.';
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
          errorMessage = 'Could not save your choice. Please try again.';
        }
      } else {
        final saved = await _settingsController.changeNotificationsEnabled(
          false,
        );
        if (_disposed) return;

        if (saved) {
          _state = NotificationsState.disabled;
          await _tasksController?.refreshReminders();
        } else {
          errorMessage = 'Could not save your choice. Please try again.';
        }
      }
    } catch (error) {
      debugPrint('Notification permission request threw: $error');
      errorMessage = 'Something went wrong. Please try again.';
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
        errorMessage = 'Could not save your choice. Please try again.';
      }
    } catch (error) {
      debugPrint('Disabling notifications threw: $error');
      if (!_disposed) {
        errorMessage = 'Something went wrong. Please try again.';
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
    disposeErrorMessages();
    super.dispose();
  }
}
