import 'package:tasky/core/enums/app_language.dart';
import 'package:tasky/core/enums/app_theme_mode.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Display texts for the values on the settings screens.
abstract final class SettingsLabels {
  static String themeMode(AppThemeMode mode, AppLocalizations l10n) {
    return switch (mode) {
      AppThemeMode.system => l10n.system,
      AppThemeMode.light => l10n.light,
      AppThemeMode.dark => l10n.dark,
    };
  }

  static String themeModeHint(AppThemeMode mode, AppLocalizations l10n) {
    return switch (mode) {
      AppThemeMode.system => l10n.followDeviceSetting,
      AppThemeMode.light => l10n.useLightTheme,
      AppThemeMode.dark => l10n.useDarkTheme,
    };
  }

  static String language(AppLanguage language, AppLocalizations l10n) {
    return switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.english => l10n.languageEnglish,
      AppLanguage.arabic => l10n.languageArabic,
    };
  }

  static String reminders({
    required bool enabled,
    required AppLocalizations l10n,
  }) {
    return enabled ? l10n.remindersOn : l10n.remindersOff;
  }
}
