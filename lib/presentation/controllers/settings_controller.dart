import 'package:flutter/material.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/core/enums/app_language.dart';
import 'package:tasky/core/enums/app_theme_mode.dart';
import 'package:tasky/core/enums/async_status.dart';
import 'package:tasky/domain/entities/app_settings.dart';
import 'package:tasky/domain/usecases/settings/get_settings.dart';
import 'package:tasky/domain/usecases/settings/save_settings.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';

class SettingsController extends ChangeNotifier with ErrorMessageMixin {
  SettingsController({
    required GetSettings getSettings,
    required SaveSettings saveSettings,
  }) : _getSettings = getSettings,
       _saveSettings = saveSettings;

  final GetSettings _getSettings;
  final SaveSettings _saveSettings;

  AppSettings _settings = const AppSettings();

  AsyncStatus _loadStatus = AsyncStatus.initial;
  AsyncStatus _saveStatus = AsyncStatus.initial;
  bool _disposed = false;

  // State

  AppSettings get settings => _settings;

  AppThemeMode get themeMode => _settings.themeMode;
  AppLanguage get language => _settings.language;
  bool get notificationsEnabled => _settings.notificationsEnabled;
  bool isAutoSyncEnabledFor(String userId) =>
      _settings.autoSyncUserIds.contains(userId);

  AsyncStatus get loadStatus => _loadStatus;
  AsyncStatus get saveStatus => _saveStatus;

  bool get isLoading => _loadStatus == AsyncStatus.loading;
  bool get isSaving => _saveStatus == AsyncStatus.loading;

  // Theme

  ThemeMode get materialThemeMode {
    switch (_settings.themeMode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  // Locale

  Locale? get locale {
    switch (_settings.language) {
      case AppLanguage.system:
        return null;
      case AppLanguage.arabic:
        return const Locale('ar');
      case AppLanguage.english:
        return const Locale('en');
    }
  }

  // Load

  Future<void> loadSettings() async {
    if (_disposed || isLoading || isSaving) return;

    _loadStatus = AsyncStatus.loading;
    clearError();
    notifyListeners();

    try {
      final result = await _getSettings();
      if (_disposed) return;
      result.when(
        ok: (settings) {
          _settings = settings;
          _loadStatus = AsyncStatus.success;
        },
        err: (failure) {
          debugPrint('Settings load failed: $failure');
          _loadStatus = AsyncStatus.failure;
          errorMessage = UiMessage.somethingWentWrong;
        },
      );
    } catch (error) {
      if (_disposed) return;
      debugPrint('Settings load threw an exception: $error');
      _loadStatus = AsyncStatus.failure;
      errorMessage = UiMessage.somethingWentWrong;
    }

    _notify();
  }

  // Update theme

  Future<bool> changeTheme(AppThemeMode mode) {
    if (_disposed || isLoading || isSaving) {
      return Future.value(false);
    }

    if (_settings.themeMode == mode) {
      return Future.value(true);
    }

    final updated = _settings.copyWith(themeMode: mode);
    return _save(updated);
  }

  // Update language

  Future<bool> changeLanguage(AppLanguage language) {
    if (_disposed || isLoading || isSaving) {
      return Future.value(false);
    }

    if (_settings.language == language) {
      return Future.value(true);
    }

    final updated = _settings.copyWith(language: language);
    return _save(updated);
  }

  // Update notifications

  Future<bool> changeNotificationsEnabled(bool enabled) {
    if (_disposed || isLoading || isSaving) {
      return Future.value(false);
    }

    if (_settings.notificationsEnabled == enabled) {
      return Future.value(true);
    }

    return _save(_settings.copyWith(notificationsEnabled: enabled));
  }

  // Update cloud sync

  Future<bool> changeAutoSync(String userId, bool enabled) {
    if (_disposed || isLoading || isSaving) {
      return Future.value(false);
    }

    if (isAutoSyncEnabledFor(userId) == enabled) {
      return Future.value(true);
    }

    final userIds = {..._settings.autoSyncUserIds};
    enabled ? userIds.add(userId) : userIds.remove(userId);
    return _save(_settings.copyWith(autoSyncUserIds: userIds));
  }

  // Save

  Future<bool> _save(AppSettings updated) async {
    if (_disposed || isLoading || isSaving) return false;

    final previous = _settings;

    _settings = updated;
    _saveStatus = AsyncStatus.loading;
    clearError();

    notifyListeners();

    var success = false;

    try {
      final result = await _saveSettings(updated);
      if (_disposed) return false;
      result.when(
        ok: (_) {
          _saveStatus = AsyncStatus.success;
          success = true;
        },
        err: (failure) {
          debugPrint('Settings save failed: $failure');
          _settings = previous;
          _saveStatus = AsyncStatus.failure;
          errorMessage = UiMessage.somethingWentWrong;
        },
      );
    } catch (error) {
      if (_disposed) return false;
      debugPrint('Settings save threw an exception: $error');
      _settings = previous;
      _saveStatus = AsyncStatus.failure;
      errorMessage = UiMessage.somethingWentWrong;
    }

    _notify();
    return success;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    super.dispose();
  }
}
