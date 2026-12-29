import 'package:equatable/equatable.dart';
import 'package:tasky/core/enums/app_language.dart';
import 'package:tasky/core/enums/app_theme_mode.dart';

class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.system,
    this.notificationsEnabled = false,
    this.autoSyncUserIds = const {},
  });

  final AppThemeMode themeMode;
  final AppLanguage language;
  final bool notificationsEnabled;

  /// Accounts that turned cloud sync on. Kept per account so that one person's
  /// choice never uploads the data of someone else using the same device.
  final Set<String> autoSyncUserIds;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppLanguage? language,
    bool? notificationsEnabled,
    Set<String>? autoSyncUserIds,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoSyncUserIds: autoSyncUserIds ?? this.autoSyncUserIds,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
    language,
    notificationsEnabled,
    autoSyncUserIds,
  ];
}
