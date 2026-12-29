import 'package:flutter/material.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';

/// Form state of the reset-password screen: first the email address, then the
/// emailed code with the new password.
class ResetPasswordController extends ChangeNotifier with ErrorMessageMixin {
  ResetPasswordController({
    required AuthController authController,
    String initialEmail = '',
  }) : _authController = authController,
       emailController = TextEditingController(text: initialEmail);

  final AuthController _authController;

  final TextEditingController emailController;
  final TextEditingController codeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  ValidationError? _emailError;
  ValidationError? _codeError;
  ValidationError? _passwordError;
  bool _codeSent = false;
  bool _isSubmitting = false;
  bool _disposed = false;

  bool get codeSent => _codeSent;
  bool get isSubmitting => _isSubmitting;
  ValidationError? get emailError => _emailError;
  ValidationError? get codeError => _codeError;
  ValidationError? get passwordError => _passwordError;

  Future<void> sendCode() async {
    if (_disposed || _isSubmitting) return;

    clearError();
    final email = emailController.text.trim();
    _emailError = Validators.email(email);
    if (_emailError != null) {
      notifyListeners();
      return;
    }

    final sent = await _run(() => _authController.requestPasswordReset(email));
    if (_disposed || !sent) return;

    _codeSent = true;
    notifyListeners();
  }

  /// Returns true when the new password is set.
  Future<bool> submit() async {
    if (_disposed || _isSubmitting) return false;

    clearError();
    final code = codeController.text.trim();
    final password = passwordController.text;
    _codeError = Validators.resetCode(code);
    _passwordError = Validators.newPassword(password);
    if (_codeError != null || _passwordError != null) {
      notifyListeners();
      return false;
    }

    return _run(
      () => _authController.resetPassword(
        email: emailController.text.trim(),
        code: code,
        newPassword: password,
      ),
    );
  }

  Future<bool> _run(Future<bool> Function() action) async {
    _isSubmitting = true;
    notifyListeners();

    final success = await action();
    if (_disposed) return false;

    _isSubmitting = false;
    if (!success) errorMessage = _authController.errorMessage;
    notifyListeners();
    return success;
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    emailController.dispose();
    codeController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
