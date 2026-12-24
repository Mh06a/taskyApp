import 'package:flutter/material.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/screens/auth/models/auth_outcome.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/formatters/credential_field_message.dart';

/// Form state of the create-account screen.
class CreateAccountController extends ChangeNotifier with ErrorMessageMixin {
  CreateAccountController({
    required AuthController authController,
    required ProfileController profileController,
  }) : _authController = authController,
       nameController = TextEditingController(
         text: profileController.profile?.name,
       ) {
    nameController.addListener(_clearNameError);
    emailController.addListener(_clearEmailError);
    passwordController.addListener(_clearPasswordError);
  }

  final AuthController _authController;

  final TextEditingController nameController;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  ValidationError? _nameError;
  ValidationError? _emailError;
  ValidationError? _passwordError;
  bool _isSubmitting = false;
  bool _disposed = false;

  bool get isSubmitting => _isSubmitting;
  String? get nameErrorText => CredentialFieldMessage.name(_nameError);
  String? get emailErrorText => CredentialFieldMessage.email(_emailError);
  String? get passwordErrorText =>
      CredentialFieldMessage.password(_passwordError);

  /// Validates the form and creates the account. Returns
  /// [AuthOutcome.failed] without a message when a field is invalid.
  Future<AuthOutcome> submit() async {
    if (_disposed || _isSubmitting) return AuthOutcome.failed;

    clearError();

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    _nameError = Validators.userName(name);
    _emailError = Validators.email(email);
    _passwordError = Validators.newPassword(password);

    if (_nameError != null || _emailError != null || _passwordError != null) {
      notifyListeners();
      return AuthOutcome.failed;
    }

    _isSubmitting = true;
    notifyListeners();

    final outcome = await _authController.signUp(
      email: email,
      password: password,
      displayName: name,
    );

    if (_disposed) return AuthOutcome.failed;

    _isSubmitting = false;

    if (outcome == AuthOutcome.failed) {
      errorMessage = _authController.errorMessage;
    }

    notifyListeners();
    return outcome;
  }

  void _clearNameError() {
    if (_disposed || _nameError == null) return;

    _nameError = null;
    notifyListeners();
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
