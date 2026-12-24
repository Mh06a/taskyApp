import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/core/enums/validation_error.dart';

/// Field-level texts for the sign-in and create-account forms.
abstract final class CredentialFieldMessage {
  static String? email(ValidationError? error) {
    return switch (error) {
      ValidationError.emailEmpty => 'Email address is required',
      ValidationError.emailInvalid => 'Enter a valid email address',
      _ => null,
    };
  }

  static String? password(ValidationError? error) {
    return switch (error) {
      ValidationError.passwordEmpty => 'Password is required',
      ValidationError.passwordTooShort =>
        'Use at least ${Limits.passwordMin} characters',
      ValidationError.passwordTooLong =>
        'Use at most ${Limits.passwordMax} characters',
      _ => null,
    };
  }

  static String? name(ValidationError? error) {
    return switch (error) {
      ValidationError.nameEmpty => 'Display name is required',
      ValidationError.nameTooLong =>
        'Name cannot exceed ${Limits.userName} characters',
      _ => null,
    };
  }
}
