import 'package:tasky/l10n/app_localizations.dart';

/// Localizes presentation messages produced by controllers without coupling
/// controller state to Flutter localization or BuildContext.
abstract final class PresentationMessageLocalizer {
  static String localize(AppLocalizations l10n, String message) {
    final translated = switch (message) {
      'Something went wrong. Please try again.' => l10n.somethingWentWrong,
      'Could not save your profile' ||
      'Could not save your profile.' => l10n.couldNotSaveProfile,
      'Could not clear data.' ||
      'Could not clear data. Please try again.' => l10n.couldNotClearData,
      'Could not request notification permission.' =>
        l10n.couldNotRequestNotifications,
      'Could not save your choice. Please try again.' =>
        l10n.couldNotSaveChoice,
      'Could not load profile. Please try again.' => l10n.couldNotLoadProfile,
      'Task title is required' => l10n.taskTitleRequiredError,
      'Name is required' ||
      'Display name is required' => l10n.nameRequiredError,
      'Email address is required' => l10n.emailRequiredError,
      'Password is required' => l10n.passwordRequiredError,
      'Enter a valid email address' ||
      'Enter a valid email address.' => l10n.emailInvalid,
      'Incorrect email or password.' => l10n.incorrectCredentials,
      'No connection. Check your internet and try again.' =>
        l10n.networkTryAgain,
      'Ready to sync' => l10n.readyToSync,
      'Syncing...' => l10n.syncing,
      'Up to date' => l10n.upToDate,
      'Offline' => l10n.offline,
      'Needs attention' => l10n.needsAttention,
      'Off' => l10n.off,
      'Shown in your greeting.' => l10n.shownInGreeting,
      'Could not select photo.' => l10n.somethingWentWrong,
      'Could not save selected photo.' => l10n.couldNotSaveProfile,
      'Could not save task. Please try again.' ||
      'Could not save task.' => l10n.couldNotSaveTaskMessage,
      'Could not update task. Please try again.' ||
      'Could not update the task.' => l10n.couldNotUpdateTaskMessage,
      'Could not update task status. Please try again.' =>
        l10n.couldNotSaveTaskStatus,
      'Could not delete task. Please try again.' ||
      'Could not delete task.' => l10n.couldNotDeleteTaskMessage,
      'Could not restore task. Please try again.' ||
      'Could not restore task.' => l10n.couldNotRestoreTaskMessage,
      _ => _localizeCountMessage(l10n, message),
    };

    if (translated != null) return translated;
    return l10n.localeName == 'ar' ? l10n.somethingWentWrong : message;
  }

  static String? _localizeCountMessage(AppLocalizations l10n, String message) {
    final patterns = <(RegExp, String Function(int))>[
      (RegExp(r'^Name cannot exceed (\d+) characters$'), l10n.nameTooLong),
      (RegExp(r'^Maximum (\d+) characters$'), l10n.maximumCharacters),
      (RegExp(r'^Use at least (\d+) characters$'), l10n.minimumCharacters),
      (RegExp(r'^Use at most (\d+) characters$'), l10n.maximumCharactersField),
      (RegExp(r'^At least (\d+) characters\.$'), l10n.atLeastCharacters),
    ];
    for (final (pattern, format) in patterns) {
      final match = pattern.firstMatch(message);
      if (match != null) return format(int.parse(match.group(1)!));
    }
    return null;
  }
}
