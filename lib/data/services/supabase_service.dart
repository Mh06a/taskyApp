import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

    try {
      await Supabase.initialize(url: url, publishableKey: key, debug: false);

      _isConfigured = true;
    } catch (_) {
      _isConfigured = false;
    }
  }
}
