import 'package:equatable/equatable.dart';
import 'package:tasky/core/enums/app_language.dart';
import 'package:tasky/core/enums/app_theme_mode.dart';

class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.system,
    this.notificationsEnabled = true,
    this.autoSyncEnabled = true,
  });

  final AppThemeMode themeMode;
  final AppLanguage language;
  final bool notificationsEnabled;
  final bool autoSyncEnabled;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppLanguage? language,
    bool? notificationsEnabled,
    bool? autoSyncEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        language,
        notificationsEnabled,
        autoSyncEnabled,
      ];
}
