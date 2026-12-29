import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';

/// The localized wording of a controller message.
extension UiMessageText on UiMessage {
  String text(AppLocalizations l10n) => switch (this) {
    UiMessage.somethingWentWrong => l10n.somethingWentWrong,
    UiMessage.pleaseWait => l10n.pleaseWait,
    UiMessage.noConnection => l10n.networkTryAgain,
    UiMessage.accountsUnavailable => l10n.accountsUnavailable,
    UiMessage.incorrectCredentials => l10n.incorrectCredentials,
    UiMessage.emailAlreadyRegistered => l10n.emailAlreadyRegistered,
    UiMessage.weakPassword => l10n.weakPassword,
    UiMessage.invalidEmail => l10n.emailInvalid,
    UiMessage.invalidCode => l10n.resetCodeInvalid,
    UiMessage.emailNotConfirmed => l10n.emailNotConfirmed,
    UiMessage.tooManyAttempts => l10n.tooManyAttempts,
    UiMessage.notSignedIn => l10n.notSignedIn,
    UiMessage.couldNotLoadProfile => l10n.couldNotLoadProfile,
    UiMessage.couldNotSaveProfile => l10n.couldNotSaveProfile,
    UiMessage.couldNotClearData => l10n.couldNotClearData,
    UiMessage.couldNotSelectPhoto => l10n.couldNotSelectPhoto,
    UiMessage.couldNotSavePhoto => l10n.couldNotSavePhoto,
    UiMessage.couldNotSaveChoice => l10n.couldNotSaveChoice,
    UiMessage.couldNotRequestNotifications => l10n.couldNotRequestNotifications,
    UiMessage.couldNotLoadTasks => l10n.couldNotLoadTasks,
    UiMessage.couldNotSaveTask => l10n.couldNotSaveTaskMessage,
    UiMessage.couldNotUpdateTask => l10n.couldNotUpdateTaskMessage,
    UiMessage.couldNotSaveTaskStatus => l10n.couldNotSaveTaskStatus,
    UiMessage.couldNotDeleteTask => l10n.couldNotDeleteTaskMessage,
    UiMessage.couldNotRestoreTask => l10n.couldNotRestoreTaskMessage,
  };
}

/// The localized text under an invalid form field, or null when it is valid.
String? fieldErrorText(AppLocalizations l10n, ValidationError? error) {
  return switch (error) {
    ValidationError.titleEmpty => l10n.taskTitleRequiredError,
    ValidationError.titleTooLong => l10n.maximumCharacters(Limits.taskTitle),
    ValidationError.descriptionTooLong => l10n.maximumCharacters(
      Limits.taskDescription,
    ),
    ValidationError.nameEmpty => l10n.nameRequiredError,
    ValidationError.nameTooLong => l10n.nameTooLong(Limits.userName),
    ValidationError.quoteTooLong => l10n.quoteTooLong(Limits.quote),
    ValidationError.emailEmpty => l10n.emailRequiredError,
    ValidationError.emailInvalid => l10n.emailInvalid,
    ValidationError.passwordEmpty => l10n.passwordRequiredError,
    ValidationError.passwordTooShort => l10n.minimumCharacters(
      Limits.passwordMin,
    ),
    ValidationError.passwordTooLong => l10n.maximumCharactersField(
      Limits.passwordMax,
    ),
    ValidationError.resetCodeInvalid => l10n.resetCodeInvalid,
    _ => null,
  };
}
