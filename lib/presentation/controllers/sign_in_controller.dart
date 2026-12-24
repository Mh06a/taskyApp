import 'package:flutter/material.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/screens/auth/models/auth_outcome.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/screens/auth/models/sign_in_step.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/formatters/credential_field_message.dart';

/// Form state of the sign-in screen.
class SignInController extends ChangeNotifier with ErrorMessageMixin {
  SignInController({
    required AuthController authController,
    required TasksController tasksController,
  }) : _authController = authController,
       _tasksController = tasksController {
    emailController.addListener(_clearEmailError);
    passwordController.addListener(_clearPasswordError);
  }

  final AuthController _authController;
  final TasksController _tasksController;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  ValidationError? _emailError;
  ValidationError? _passwordError;
  bool _isSubmitting = false;
  bool _disposed = false;

  bool get isSubmitting => _isSubmitting;
  String? get emailErrorText => CredentialFieldMessage.email(_emailError);
  String? get passwordErrorText =>
      CredentialFieldMessage.password(_passwordError);

  String get email => emailController.text.trim();
  String get password => passwordController.text;

  /// Validates the form. When the device holds guest tasks the sign-in is
  /// postponed until the user chose what to do with them.
  Future<SignInStep> submit() async {
    if (_disposed || _isSubmitting) return SignInStep.failed;

    clearError();

    _emailError = Validators.email(email);
    _passwordError = Validators.signInPassword(password);

    if (_emailError != null || _passwordError != null) {
      notifyListeners();
      return SignInStep.invalid;
    }

    if (_authController.isGuest && _tasksController.hasTasks) {
      return SignInStep.chooseGuestData;
    }

    _isSubmitting = true;
    notifyListeners();

    final outcome = await _authController.signIn(
      email: email,
      password: password,
      strategy: GuestDataMergeStrategy.merge,
    );

    if (_disposed) return SignInStep.failed;

    _isSubmitting = false;

    if (outcome == AuthOutcome.success) {
      notifyListeners();
      return SignInStep.signedIn;
    }

    errorMessage = _authController.errorMessage;
    notifyListeners();
    return SignInStep.failed;
  }

  void _clearEmailError() {
    if (_disposed || _emailError == null) return;

    _emailError = null;
    notifyListeners();
  }

  void _clearPasswordError() {
    if (_disposed || _passwordError == null) return;

    _passwordError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
