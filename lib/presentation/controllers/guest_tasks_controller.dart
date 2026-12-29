import 'package:flutter/foundation.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/screens/auth/models/auth_outcome.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/screens/auth/models/guest_import_phase.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

/// Lets the user import the tasks created as a guest into the account they
/// are signing in to, or keep them on this device only.
class GuestTasksController extends ChangeNotifier with ErrorMessageMixin {
  GuestTasksController({
    required AuthController authController,
    required TasksController tasksController,
    required this.email,
    required String password,
  }) : _authController = authController,
       _password = password,
       _previewInstances = _firstInstancePerTask(tasksController.instances);

  static const int previewLimit = 3;

  final AuthController _authController;
  final String _password;
  final String email;

  /// Guest tasks as they were when the screen opened. Signing in replaces the
  /// tasks held by the tasks controller, so they are captured up front.
  final List<TaskInstance> _previewInstances;

  GuestImportPhase _phase = GuestImportPhase.choosing;
  bool _disposed = false;

  GuestImportPhase get phase => _phase;
  int get taskCount => _previewInstances.length;
  List<TaskInstance> get preview =>
      _previewInstances.take(previewLimit).toList(growable: false);
  int get hiddenCount => taskCount - preview.length;

  /// Signs in and moves the guest tasks into the account.
  /// Returns true when the user is signed in.
  Future<bool> importTasks() {
    return _signIn(
      strategy: GuestDataMergeStrategy.merge,
      successPhase: GuestImportPhase.importing,
    );
  }

  /// Signs in and leaves the guest tasks on this device, separate from the
  /// account. Returns true when the user is signed in.
  Future<bool> continueWithoutImport() {
    return _signIn(
      strategy: GuestDataMergeStrategy.keepSeparate,
      successPhase: GuestImportPhase.skipped,
    );
  }

  Future<bool> _signIn({
    required GuestDataMergeStrategy strategy,
    required GuestImportPhase successPhase,
  }) async {
    if (_disposed || _phase == GuestImportPhase.importing) return false;

    _phase = GuestImportPhase.importing;
    clearError();
    notifyListeners();

    final outcome = await _authController.signIn(
      email: email,
      password: _password,
      strategy: strategy,
    );

    if (_disposed) return false;

    if (outcome == AuthOutcome.success) {
      _phase = successPhase;
      notifyListeners();
      return true;
    }

    _phase = GuestImportPhase.choosing;
    errorMessage = _authController.errorMessage;
    notifyListeners();
    return false;
  }

  static List<TaskInstance> _firstInstancePerTask(
    List<TaskInstance> instances,
  ) {
    final seen = <String>{};

    return [
      for (final instance in instances)
        if (seen.add(instance.task.id)) instance,
    ];
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    super.dispose();
  }
}
