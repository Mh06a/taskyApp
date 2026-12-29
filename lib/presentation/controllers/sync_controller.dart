import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/core/enums/sync_status.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/domain/usecases/sync/sync_tasks.dart';
import 'package:tasky/domain/usecases/sync/watch_sync_status.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/screens/sync/models/sync_phase.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/formatters/auth_failure_message.dart';

/// Optional cloud sync for a signed-in account.
///
/// Sync runs when the user turns it on, taps "Sync now", and once per signed
/// in account while the setting is on (at app start or right after signing in).
class SyncController extends ChangeNotifier with ErrorMessageMixin {
  SyncController({
    required SyncTasks syncTasks,
    required WatchSyncStatus watchSyncStatus,
    required AuthController authController,
    required SettingsController settingsController,
    required TasksController tasksController,
  }) : _syncTasks = syncTasks,
       _authController = authController,
       _settingsController = settingsController,
       _tasksController = tasksController {
    _subscription = watchSyncStatus().listen(_onStatus);
    _authController.addListener(_syncOnceIfEnabled);
    _settingsController.addListener(_syncOnceIfEnabled);
  }

  final SyncTasks _syncTasks;
  final AuthController _authController;
  final SettingsController _settingsController;
  final TasksController _tasksController;

  StreamSubscription<SyncStatus>? _subscription;

  SyncPhase _phase = SyncPhase.idle;
  DateTime? _lastSyncedAt;
  String? _autoSyncedUserId;
  bool _disposed = false;

  bool get isEnabled {
    final user = _authController.user;
    return user != null &&
        !user.isGuest &&
        _settingsController.isAutoSyncEnabledFor(user.id);
  }

  bool get isSignedIn => !_authController.isGuest;
  bool get isSyncing => _phase == SyncPhase.syncing;
  SyncPhase get phase => _phase;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  Future<void> setEnabled(bool enabled) async {
    final userId = _authController.user?.id;
    if (_disposed || userId == null || _authController.isGuest) return;

    final saved = await _settingsController.changeAutoSync(userId, enabled);
    if (_disposed) return;

    if (!saved) {
      errorMessage = UiMessage.couldNotSaveChoice;
      return;
    }

    if (enabled) await syncNow();
    _notify();
  }

  Future<void> syncNow() async {
    final userId = _authController.user?.id;

    if (_disposed || isSyncing || userId == null || _authController.isGuest) {
      return;
    }

    _autoSyncedUserId = userId;
    _phase = SyncPhase.syncing;
    clearError();
    notifyListeners();

    try {
      final result = await _syncTasks(userId);
      if (_disposed) return;

      final failure = result.failureOrNull;
      if (failure != null) {
        _phase = failure is NetworkFailure
            ? SyncPhase.offline
            : SyncPhase.failed;
        errorMessage = AuthFailureMessage.of(failure);
      } else {
        _phase = SyncPhase.upToDate;
        _lastSyncedAt = result.valueOrNull?.lastSyncedAt;
        await _tasksController.loadTasks();
      }
    } catch (error) {
      debugPrint('Sync threw an exception: $error');
      if (_disposed) return;
      _phase = SyncPhase.failed;
      errorMessage = UiMessage.somethingWentWrong;
    }

    _notify();
  }

  void _syncOnceIfEnabled() {
    final userId = _authController.user?.id;

    if (_disposed) return;

    // Signed out: the next sign-in, even to the same account, syncs again.
    if (userId == null || _authController.isGuest) {
      _autoSyncedUserId = null;
      _lastSyncedAt = null;
      _phase = SyncPhase.idle;
      return;
    }

    if (!isEnabled || isSyncing) return;
    if (_autoSyncedUserId == userId) return;

    unawaited(syncNow());
  }

  void _onStatus(SyncStatus status) {
    if (_disposed) return;

    final next = switch (status) {
      SyncStatus.idle => _phase,
      SyncStatus.syncing => SyncPhase.syncing,
      SyncStatus.success => SyncPhase.upToDate,
      SyncStatus.error => SyncPhase.failed,
    };

    if (next == _phase) return;

    _phase = next;
    notifyListeners();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _authController.removeListener(_syncOnceIfEnabled);
    _settingsController.removeListener(_syncOnceIfEnabled);
    disposeErrorMessages();
    super.dispose();
  }
}
