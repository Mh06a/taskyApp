import 'package:tasky/core/enums/auth_error_code.dart';
import 'package:tasky/core/errors/failure.dart';

/// Turns a [Failure] from an authentication or sync call into text for the
/// user. Failures only carry codes; this is the single place that words them.
abstract final class AuthFailureMessage {
  static String of(Failure failure) {
    return switch (failure) {
      AuthFailure(:final code) => _forCode(code),
      NetworkFailure() => 'No connection. Check your internet and try again.',
      ConfigurationFailure() =>
        'Accounts are not available in this build of the app.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  static String _forCode(AuthErrorCode code) {
    return switch (code) {
      AuthErrorCode.invalidCredentials => 'Incorrect email or password.',
      AuthErrorCode.emailAlreadyRegistered =>
        'An account with this email already exists. Try signing in.',
      AuthErrorCode.weakPassword => 'Choose a stronger password.',
      AuthErrorCode.invalidEmail => 'Enter a valid email address.',
      AuthErrorCode.emailNotConfirmed =>
        'Confirm your email address first, then sign in.',
      AuthErrorCode.rateLimited =>
        'Too many attempts. Please wait a moment and try again.',
      AuthErrorCode.notSignedIn => 'You are not signed in.',
      AuthErrorCode.unknown => 'Something went wrong. Please try again.',
    };
  }
}
