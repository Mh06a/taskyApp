import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/services/secure_session_storage.dart';

class SupabaseService {
  SupabaseService({String? url, String? publishableKey})
    : _urlOverride = url,
      _keyOverride = publishableKey;

  final String? _urlOverride;
  final String? _keyOverride;

  bool _isConfigured = false;
  bool _dotenvLoaded = false;

  bool get isConfigured => _isConfigured;

  SupabaseClient? get client {
    if (!isConfigured) return null;

    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
      _dotenvLoaded = true;
    } catch (_) {
      _dotenvLoaded = false;
    }

    final environment = _dotenvLoaded ? dotenv.env : <String, String>{};

    final url = (_urlOverride ?? environment['supabase_url'])?.trim() ?? '';

    final key =
        (_keyOverride ?? environment['supabase_publishable_key'])?.trim() ?? '';

    if (url.isEmpty || key.isEmpty) {
      _isConfigured = false;
      return;
    }

    if (!isSafeConfiguration(url: url, key: key)) {
      debugPrint(
        'Supabase is disabled: use an https URL and the publishable key. '
        'A secret key must never be shipped inside the app.',
      );
      _isConfigured = false;
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        publishableKey: key,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          localStorage: SecureSessionStorage(
            sessionKey: SecureSessionStorage.defaultKeyFor(url),
          ),
          // Tasky has no sign-in links. Left on, any app on the device could
          // open Tasky with a link carrying its own tokens and silently sign
          // the user in to someone else's account.
          detectSessionInUri: false,
        ),
      );

      _isConfigured = true;
    } catch (_) {
      _isConfigured = false;
    }
  }

  /// Rejects keys that bypass Row Level Security: everything in `.env` is
  /// readable by anyone who has the app.
  @visibleForTesting
  static bool isSafeConfiguration({required String url, required String key}) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return false;
    final isLocal = const {
      'localhost',
      '127.0.0.1',
      '10.0.2.2',
    }.contains(uri.host);
    if (uri.scheme != 'https' && !(isLocal && uri.scheme == 'http')) {
      return false;
    }

    if (key.startsWith('sb_secret_')) return false;

    final parts = key.split('.');
    if (parts.length != 3) return true;
    try {
      final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return claims is Map && claims['role'] == 'anon';
    } on FormatException {
      return false;
    }
  }
}
