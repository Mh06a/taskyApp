import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

/// Removes the active user's data from this device.
class PrivacyController extends ChangeNotifier with ErrorMessageMixin {
  PrivacyController({
    required ProfileController profileController,
    required TasksController tasksController,
  }) : _profileController = profileController,
       _tasksController = tasksController;

  final ProfileController _profileController;
  final TasksController _tasksController;

  bool _isClearing = false;
  bool _disposed = false;

  bool get isClearing => _isClearing;

  Future<bool> clearDeviceData() async {
    if (_disposed || _isClearing) return false;

    if (_tasksController.hasPendingOperations) {
      errorMessage = UiMessage.pleaseWait;
      return false;
    }

    _isClearing = true;
    clearError();
    notifyListeners();

    try {
      final cleared = await _profileController.clearUserData();
      if (_disposed) return false;

      if (!cleared) {
        errorMessage =
            _profileController.errorMessage ?? UiMessage.couldNotClearData;
        return false;
      }

      _tasksController.clearLocalTasks();
      return true;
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
