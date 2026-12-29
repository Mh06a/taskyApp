import 'package:tasky/core/enums/auth_error_code.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';

/// Turns a [Failure] from an authentication or sync call into the message
/// shown to the user.
abstract final class AuthFailureMessage {
  static UiMessage of(Failure failure) {
    return switch (failure) {
      AuthFailure(:final code) => _forCode(code),
      NetworkFailure() => UiMessage.noConnection,
      ConfigurationFailure() => UiMessage.accountsUnavailable,
      _ => UiMessage.somethingWentWrong,
    };
  }

  static UiMessage _forCode(AuthErrorCode code) {
    return switch (code) {
      AuthErrorCode.invalidCredentials => UiMessage.incorrectCredentials,
      AuthErrorCode.emailAlreadyRegistered => UiMessage.emailAlreadyRegistered,
      AuthErrorCode.weakPassword => UiMessage.weakPassword,
      AuthErrorCode.invalidEmail => UiMessage.invalidEmail,
      AuthErrorCode.invalidCode => UiMessage.invalidCode,
      AuthErrorCode.emailNotConfirmed => UiMessage.emailNotConfirmed,
      AuthErrorCode.rateLimited => UiMessage.tooManyAttempts,
      AuthErrorCode.notSignedIn => UiMessage.notSignedIn,
      AuthErrorCode.unknown => UiMessage.somethingWentWrong,
    };
  }
}
