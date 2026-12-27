import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/core/enums/async_status.dart';
import 'package:tasky/domain/entities/user_profile.dart';
import 'package:tasky/domain/usecases/profile/clear_user_data.dart';
import 'package:tasky/domain/usecases/profile/get_profile.dart';
import 'package:tasky/domain/usecases/profile/save_profile.dart';
import 'package:tasky/domain/usecases/auth/get_current_user.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';

class ProfileController extends ChangeNotifier with ErrorMessageMixin {
  ProfileController({
    required GetProfile getProfile,
    required SaveProfile saveProfile,
    required ClearUserData clearUserData,
    required GetCurrentUser getCurrentUser,
  }) : _getProfile = getProfile,
       _saveProfile = saveProfile,
       _clearUserData = clearUserData,
       _getCurrentUser = getCurrentUser;

  final GetProfile _getProfile;
  final SaveProfile _saveProfile;
  final ClearUserData _clearUserData;
  final GetCurrentUser _getCurrentUser;
  String? _userId;

  UserProfile? _profile;

  AsyncStatus _loadStatus = AsyncStatus.initial;
  AsyncStatus _saveStatus = AsyncStatus.initial;
  AsyncStatus _clearStatus = AsyncStatus.initial;
  bool _disposed = false;
  Future<void>? _loading;

  // State

  UserProfile? get profile => _profile;
  String? get activeUserId => _userId;

  AsyncStatus get loadStatus => _loadStatus;
  AsyncStatus get saveStatus => _saveStatus;
  AsyncStatus get clearStatus => _clearStatus;

  bool get isLoading => _loadStatus == AsyncStatus.loading;
  bool get isSaving => _saveStatus == AsyncStatus.loading;
  bool get isClearing => _clearStatus == AsyncStatus.loading;

  // Derived

  String get displayName {
    final name = _profile?.name.trim() ?? '';
    return name;
  }

  // Load

  Future<void> loadProfile() async {
    // Start-up and sign-in may both ask at once. Wait for the running load so
    // the caller never reads a half-loaded profile.
    while (_loading != null) {
      await _loading;
    }
    if (_disposed || isLoading || isSaving || isClearing) return;

    final load = _loadProfile();
    _loading = load;
    try {
      await load;
    } finally {
      _loading = null;
    }
  }

  Future<void> _loadProfile() async {
    _loadStatus = AsyncStatus.loading;
    clearError();
    notifyListeners();

    try {
      final userResult = await _getCurrentUser();
      if (_disposed) return;
      final user = userResult.valueOrNull;
      if (user == null || user.id.trim().isEmpty) {
        _userId = null;
        _profile = null;
        _loadStatus = AsyncStatus.failure;
        errorMessage = UiMessage.couldNotLoadProfile;
        _notify();
        return;
      }
      if (_userId != user.id) {
        _userId = user.id;
        _profile = null;
      }
      final result = await _getProfile(user.id);
      if (_disposed) return;

      result.when(
        ok: (profile) {
          _profile = profile;
          _loadStatus = AsyncStatus.success;
        },
        err: (failure) {
          debugPrint('Profile load failed: $failure');
          _loadStatus = AsyncStatus.failure;
          errorMessage = UiMessage.somethingWentWrong;
        },
      );
    } catch (error) {
      if (_disposed) return;
      debugPrint('Profile load threw an exception: $error');
      _loadStatus = AsyncStatus.failure;
      errorMessage = UiMessage.couldNotLoadProfile;
    }
    _notify();
  }

  // Save

  Future<bool> save({
    required String name,
    String quote = '',
    String? avatarPath,
    bool removeAvatar = false,
  }) async {
    if (_disposed || isLoading || isSaving || isClearing) return false;

    _saveStatus = AsyncStatus.loading;
    clearError();
    notifyListeners();

    final current = _profile;

    final userId = _userId;
    if (userId == null) {
      _saveStatus = AsyncStatus.failure;
      errorMessage = UiMessage.couldNotSaveProfile;
      notifyListeners();
      return false;
    }
    final nextAvatarPath = removeAvatar
        ? null
        : avatarPath ?? current?.avatarPath;
    final updatedProfile =
        current?.copyWith(
          name: name,
          quote: quote,
          avatarPath: nextAvatarPath,
          avatarStoragePath: nextAvatarPath == current.avatarPath
              ? current.avatarStoragePath
              : null,
        ) ??
        UserProfile(
          userId: userId,
          name: name,
          quote: quote,
          avatarPath: nextAvatarPath,
        );

    var success = false;

    try {
      final result = await _saveProfile(updatedProfile);
      if (_disposed) return false;

      result.when(
        ok: (savedProfile) {
          _profile = savedProfile;
          _saveStatus = AsyncStatus.success;
          success = true;
        },
        err: (failure) {
          debugPrint('Profile save failed: $failure');
          _saveStatus = AsyncStatus.failure;
          errorMessage = UiMessage.somethingWentWrong;
        },
      );
    } catch (error) {
      if (_disposed) return false;
      debugPrint('Profile save threw an exception: $error');
      _saveStatus = AsyncStatus.failure;
      errorMessage = UiMessage.couldNotSaveProfile;
    }

    _notify();
    return success;
  }

  // Clear user data

  Future<bool> clearUserData() async {
    if (_disposed || isLoading || isSaving || isClearing) return false;

    _clearStatus = AsyncStatus.loading;
    clearError();
    notifyListeners();

    var success = false;

    final userId = _userId;
    if (userId == null) {
      _clearStatus = AsyncStatus.failure;
      errorMessage = UiMessage.couldNotClearData;
      notifyListeners();
      return false;
    }
    try {
      final result = await _clearUserData(userId);
      if (_disposed) return false;

      result.when(
        ok: (_) {
          _profile = null;
          _clearStatus = AsyncStatus.success;
          success = true;
        },
        err: (failure) {
          debugPrint('Profile clear failed: $failure');
          _clearStatus = AsyncStatus.failure;
          errorMessage = UiMessage.couldNotClearData;
        },
      );
    } catch (error) {
      if (_disposed) return false;
      debugPrint('Profile clear threw an exception: $error');
      _clearStatus = AsyncStatus.failure;
      errorMessage = UiMessage.couldNotClearData;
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
