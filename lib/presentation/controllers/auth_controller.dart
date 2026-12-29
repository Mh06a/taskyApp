import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/auth_result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/usecases/auth/delete_account.dart';
import 'package:tasky/domain/usecases/auth/request_password_reset.dart';
import 'package:tasky/domain/usecases/auth/reset_password.dart';
import 'package:tasky/domain/usecases/auth/sign_in_with_email.dart';
import 'package:tasky/domain/usecases/auth/sign_out.dart';
import 'package:tasky/domain/usecases/auth/sign_up_with_email.dart';
import 'package:tasky/domain/usecases/auth/watch_auth_state.dart';
import 'package:tasky/presentation/screens/auth/models/auth_outcome.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/formatters/auth_failure_message.dart';

/// The signed-in session of the app: who the user is (a guest or an account)
/// and the actions that change it.
///
/// After every change of user it reloads the profile and the tasks so the
/// rest of the UI always shows the data of the active user.
class AuthController extends ChangeNotifier with ErrorMessageMixin {
  AuthController({
    required WatchAuthState watchAuthState,
    required SignInWithEmail signInWithEmail,
    required SignUpWithEmail signUpWithEmail,
    required SignOut signOut,
    required RequestPasswordReset requestPasswordReset,
    required ResetPassword resetPassword,
    required DeleteAccount deleteAccount,
    required ProfileController profileController,
    required TasksController tasksController,
  }) : _signInWithEmail = signInWithEmail,
       _signUpWithEmail = signUpWithEmail,
       _signOut = signOut,
       _requestPasswordReset = requestPasswordReset,
       _resetPassword = resetPassword,
       _deleteAccount = deleteAccount,
       _profileController = profileController,
       _tasksController = tasksController {
    _subscription = watchAuthState().listen(_onAuthState);
  }

  final SignInWithEmail _signInWithEmail;
  final SignUpWithEmail _signUpWithEmail;
  final SignOut _signOut;
  final RequestPasswordReset _requestPasswordReset;
  final ResetPassword _resetPassword;
  final DeleteAccount _deleteAccount;
  final ProfileController _profileController;
  final TasksController _tasksController;

  StreamSubscription<Result<User?>>? _subscription;

  User? _user;
  bool _isBusy = false;
  bool _disposed = false;

  User? get user => _user;
  bool get isGuest => _user?.isGuest ?? true;
  String? get email => _user?.email;
  bool get isBusy => _isBusy;

  Future<AuthOutcome> signIn({
    required String email,
    required String password,
    required GuestDataMergeStrategy strategy,
  }) {
    return _authenticate(
      () => _signInWithEmail(
        email: email,
        password: password,
        guestDataStrategy: strategy,
      ),
    );
  }

  /// Creates an account. Local guest data is always kept and moved into the
  /// new account.
  Future<AuthOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final outcome = await _authenticate(
      () => _signUpWithEmail(
        email: email,
        password: password,
        guestDataStrategy: GuestDataMergeStrategy.merge,
      ),
    );

    final name = displayName?.trim() ?? '';
    if (outcome == AuthOutcome.success && name.isNotEmpty && !_disposed) {
      await _profileController.save(
        name: name,
        quote: _profileController.profile?.quote ?? '',
      );
    }

    return outcome;
  }

  /// [everywhere] also ends the sessions on the user's other devices.
  /// [removeLocalData] deletes the account's tasks and profile from this
  /// device; it happens first, so a failure leaves the user signed in and able
  /// to try again.
  Future<bool> signOut({
    bool everywhere = false,
    bool removeLocalData = false,
  }) {
    return _run('Sign out', () async {
      if (removeLocalData && !await _profileController.clearUserData()) {
        errorMessage = UiMessage.couldNotClearData;
        return false;
      }
      if (!_succeeded(await _signOut(everywhere: everywhere))) return false;

      await _reloadData();
      return true;
    });
  }

  Future<bool> requestPasswordReset(String email) {
    return _run(
      'Password reset request',
      () async => _succeeded(await _requestPasswordReset(email)),
    );
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _run(
      'Password reset',
      () async => _succeeded(
        await _resetPassword(
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      ),
    );
  }

  /// Deletes the account in the cloud, then its data on this device.
  Future<bool> deleteAccount() {
    return _run('Account deletion', () async {
      if (!_succeeded(await _deleteAccount())) return false;

      // The account is gone either way, so a failure here is not an error of
      // the deletion itself.
      if (!await _profileController.clearUserData()) {
        debugPrint('Local data of the deleted account could not be removed.');
      }
      await _reloadData();
      return true;
    });
  }

  bool _succeeded(Result<void> result) {
    if (_disposed) return false;
    final failure = result.failureOrNull;
    if (failure == null) return true;
    errorMessage = AuthFailureMessage.of(failure);
    return false;
  }

  Future<bool> _run(String label, Future<bool> Function() action) async {
    if (_disposed || _isBusy) return false;

    _setBusy(true);
    clearError();

    try {
      return await action();
    } catch (error) {
      debugPrint('$label threw an exception: $error');
      errorMessage = UiMessage.somethingWentWrong;
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<AuthOutcome> _authenticate(
    Future<Result<AuthResult>> Function() action,
  ) async {
    if (_disposed || _isBusy) return AuthOutcome.failed;

    _setBusy(true);
    clearError();

    try {
      final result = await action();
      if (_disposed) return AuthOutcome.failed;

      final failure = result.failureOrNull;
      if (failure != null) {
        errorMessage = AuthFailureMessage.of(failure);
        return AuthOutcome.failed;
      }

      switch (result.valueOrNull) {
        case AuthSuccess(:final user):
          _user = user;
          await _reloadData();
          return AuthOutcome.success;
        case EmailConfirmationRequired():
          return AuthOutcome.confirmationRequired;
        case null:
          errorMessage = UiMessage.somethingWentWrong;
          return AuthOutcome.failed;
      }
    } catch (error) {
      debugPrint('Authentication threw an exception: $error');
      errorMessage = UiMessage.somethingWentWrong;
      return AuthOutcome.failed;
    } finally {
      _setBusy(false);
    }
  }

  void _onAuthState(Result<User?> event) {
    if (_disposed) return;

    final next = event.valueOrNull;
    final changed = next?.id != _user?.id;

    _user = next;
    notifyListeners();

    // A change we did not start (for example an expired session).
    if (changed && !_isBusy) unawaited(_reloadData());
  }

  Future<void> _reloadData() async {
    await _profileController.loadProfile();
    await _tasksController.loadTasks();
  }

  void _setBusy(bool value) {
    if (_disposed) return;
    _isBusy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    disposeErrorMessages();
    super.dispose();
  }
}
