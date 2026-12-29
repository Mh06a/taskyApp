import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

/// Removes the active user's data from this device.
class PrivacyController extends ChangeNotifier with ErrorMessageMixin {
  PrivacyController({
    required ProfileController profileController,
    required TasksController tasksController,
    required AuthController authController,
    required SyncController syncController,
  }) : _authController = authController,
       _syncController = syncController,
       _profileController = profileController,
       _tasksController = tasksController;

  final ProfileController _profileController;
  final TasksController _tasksController;
  final AuthController _authController;
  final SyncController _syncController;

  bool _isClearing = false;
  bool _disposed = false;

  bool get isClearing => _isClearing;

  bool get canDeleteAccount => !_authController.isGuest;

  /// Clears this device. An account is signed out as well; otherwise the next
  /// sync would bring its data straight back.
  Future<bool> clearDeviceData() {
    return _run(() async {
      if (!_authController.isGuest) {
        final done = await _authController.signOut(removeLocalData: true);
        return (done, _authController.errorMessage);
      }
      final done = await _profileController.clearUserData();
      if (done) _tasksController.clearLocalTasks();
      return (done, _profileController.errorMessage);
    });
  }

  Future<bool> deleteAccount() {
    return _run(() async {
      final done = await _authController.deleteAccount();
      return (done, _authController.errorMessage);
    });
  }

  /// After clearing, the guest may still have a profile and tasks of their own.
  bool get needsWelcome => _profileController.profile == null;

  Future<bool> _run(Future<(bool, UiMessage?)> Function() action) async {
    if (_disposed || _isClearing) return false;

    // A running sync would write the removed rows again.
    if (_tasksController.hasPendingOperations || _syncController.isSyncing) {
      errorMessage = UiMessage.pleaseWait;
      return false;
    }

    _isClearing = true;
    clearError();
    notifyListeners();

    try {
      final (done, error) = await action();
      if (_disposed) return false;

      if (!done) errorMessage = error ?? UiMessage.couldNotClearData;
      return done;
    } finally {
      if (!_disposed) {
        _isClearing = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    super.dispose();
  }
}
