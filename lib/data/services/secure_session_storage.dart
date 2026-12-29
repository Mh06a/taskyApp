import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keeps the Supabase session (including the refresh token) in the Android
/// Keystore / iOS Keychain instead of plain-text preferences.
///
/// There is no plain-text fallback: when the secure store is unavailable the
/// session lives in memory only and the user signs in again next time.
final class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({
    required this.sessionKey,
    FlutterSecureStorage storage = const FlutterSecureStorage(
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  }) : _storage = storage;

  /// The key supabase_flutter uses by default for the project at [url]. The
  /// plain-text session of older app versions is stored under it.
  static String defaultKeyFor(String url) =>
      'sb-${Uri.parse(url).host.split('.').first}-auth-token';

  /// False or missing means that whatever the secure store holds is stale. The
  /// iOS Keychain outlives an uninstall, and a delete can fail.
  static const String _validKey = 'secure_session_valid';

  final String sessionKey;
  final FlutterSecureStorage _storage;
  late final SharedPreferences _preferences;

  @override
  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();

    final legacy = _preferences.getString(sessionKey);
    if (legacy != null) {
      await persistSession(legacy);
      await _preferences.remove(sessionKey);
      return;
    }

    if (_preferences.getBool(_validKey) != true) {
      await removePersistedSession();
    }
  }

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;

  @override
  Future<String?> accessToken() async {
    if (_preferences.getBool(_validKey) != true) return null;
    try {
      return await _storage.read(key: sessionKey);
    } catch (error) {
      debugPrint('Secure session read failed: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    try {
      await _storage.write(key: sessionKey, value: persistSessionString);
      await _preferences.setBool(_validKey, true);
    } catch (error) {
      debugPrint('Secure session write failed: ${error.runtimeType}');
    }
  }

  @override
  Future<void> removePersistedSession() async {
    await _preferences.setBool(_validKey, false);
    try {
      await _storage.delete(key: sessionKey);
    } catch (error) {
      debugPrint('Secure session delete failed: ${error.runtimeType}');
    }
  }
}
