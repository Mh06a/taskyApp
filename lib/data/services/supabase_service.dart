import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService({String? url, String? publishableKey})
    : _urlOverride = url,
      _keyOverride = publishableKey;

  final String? _urlOverride;
  final String? _keyOverride;
  bool _isConfigured = false;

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
    } catch (_) {
      // Fail gracefully if .env file is missing or unreadable
    }

    final url = (_urlOverride ?? dotenv.env['supabase_url'])?.trim() ?? '';
    final key =
        (_keyOverride ?? dotenv.env['supabase_publishable_key'])?.trim() ?? '';

    if (url.isEmpty || key.isEmpty) {
      _isConfigured = false;
      return;
    }

    try {
      await Supabase.initialize(url: url, anonKey: key, debug: false);
      _isConfigured = true;
    } catch (_) {
      _isConfigured = false;
    }
  }
}
