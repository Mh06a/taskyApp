import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:tasky/core/enums/auth_error_code.dart';
import 'package:tasky/core/errors/exceptions.dart' as tasky_exceptions;
import 'package:tasky/data/datasources/remote/auth_remote_data_source.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/data/services/supabase_service.dart';

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._supabaseService);

  final SupabaseService _supabaseService;

  @override
  bool get isConfigured => _supabaseService.isConfigured;

  sb.SupabaseClient? get _client => _supabaseService.client;

  @override
  UserModel? getCurrentUser() {
    final client = _client;
    if (client == null) return null;

    final session = client.auth.currentSession;
    final user = client.auth.currentUser ?? session?.user;
    if (user == null || session == null) return null;

    return UserModel(
      id: user.id,
      email: user.email,
      isGuest: false,
      createdAt: DateTime.parse(user.createdAt),
    );
  }

  @override
  Stream<UserModel?> watchAuthState() {
    final client = _client;
    if (client == null) return Stream.value(null);

    return client.auth.onAuthStateChange.map((data) {
      final session = data.session;
      final user = session?.user ?? client.auth.currentUser;
      if (user == null || session == null) return null;

      return UserModel(
        id: user.id,
        email: user.email,
        isGuest: false,
        createdAt: DateTime.parse(user.createdAt),
      );
    });
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null || !isConfigured) {
      throw const tasky_exceptions.ConfigurationException(
        'Supabase authentication is not configured. Missing credentials.',
      );
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user ?? response.session?.user;
      if (user == null || response.session == null) {
        throw const tasky_exceptions.AuthException(
          'Sign in failed. Valid session required.',
        );
      }

      return UserModel(
        id: user.id,
        email: user.email,
        isGuest: false,
        createdAt: DateTime.parse(user.createdAt),
      );
    } catch (e) {
      throw _translate(e);
    }
  }

  @override
  Future<({UserModel user, bool isPendingConfirmation})> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null || !isConfigured) {
      throw const tasky_exceptions.ConfigurationException(
        'Supabase authentication is not configured. Missing credentials.',
      );
    }

    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user ?? response.session?.user;
      if (user == null) {
        throw const tasky_exceptions.AuthException(
          'Sign up failed. No user returned.',
        );
      }

      final userModel = UserModel(
        id: user.id,
        email: user.email,
        isGuest: false,
        createdAt: DateTime.parse(user.createdAt),
      );

      final isPendingConfirmation = response.session == null;
      return (user: userModel, isPendingConfirmation: isPendingConfirmation);
    } catch (e) {
      throw _translate(e);
    }
  }

  @override
  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    try {
      await client.auth.signOut();
    } catch (e) {
      throw _translate(e);
    }
  }

  sb.SupabaseClient _requireClient() {
    final client = _client;
    if (client == null || !isConfigured) {
      throw const tasky_exceptions.ConfigurationException(
        'Supabase authentication is not configured. Missing credentials.',
      );
    }
    return client;
  }

  @override
  Future<void> signOutOtherDevices() async {
    final client = _requireClient();
    try {
      await client.auth.signOut(scope: sb.SignOutScope.others);
    } catch (e) {
      throw _translate(e);
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    final client = _requireClient();
    try {
      await client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw _translate(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final client = _requireClient();
    try {
      // A valid code opens a session, which is only used to set the password.
      await client.auth.verifyOTP(
        email: email,
        token: code,
        type: sb.OtpType.recovery,
      );
      await client.auth.updateUser(sb.UserAttributes(password: newPassword));
      // Whoever knew the old password must lose access as well.
      await client.auth.signOut(scope: sb.SignOutScope.others);
    } catch (e) {
      throw _translate(e);
    } finally {
      try {
        await client.auth.signOut();
      } catch (_) {
        // The SDK drops the local session before it contacts the server.
      }
    }
  }

  @override
  Future<void> deleteAccount() async {
    final client = _requireClient();
    final userId = client.auth.currentSession?.user.id;
    if (userId == null) {
      throw const tasky_exceptions.AuthException(
        'No active session.',
        code: AuthErrorCode.notSignedIn,
      );
    }

    try {
      // Files are not covered by the database function.
      final bucket = client.storage.from('tasky-avatars');
      final files = await bucket.list(path: userId);
      if (files.isNotEmpty) {
        await bucket.remove([for (final f in files) '$userId/${f.name}']);
      }
      await client.rpc<void>('delete_own_account');
    } catch (e) {
      throw _translate(e);
    }

    try {
      await client.auth.signOut();
    } catch (_) {
      // The account is gone; the local session is already dropped.
    }
  }

  /// Converts anything the SDK throws into a typed exception. Server text is
  /// never forwarded: the UI shows its own localized message for each code.
  Object _translate(Object e) {
    if (e is tasky_exceptions.AuthException ||
        e is tasky_exceptions.ConfigurationException ||
        e is tasky_exceptions.NetworkException) {
      return e;
    }
    if (e is sb.AuthRetryableFetchException ||
        e is SocketException ||
        e is TimeoutException ||
        e is HttpException) {
      return tasky_exceptions.NetworkException(e.toString());
    }
    if (e is sb.AuthException) {
      final message = e.message.toLowerCase();
      final status = int.tryParse(e.statusCode ?? '');
      final code = switch (message) {
        _ when message.contains('invalid login credentials') =>
          AuthErrorCode.invalidCredentials,
        _
            when message.contains('already registered') ||
                message.contains('already been registered') =>
          AuthErrorCode.emailAlreadyRegistered,
        _
            when message.contains('password should be at least') ||
                message.contains('weak password') =>
          AuthErrorCode.weakPassword,
        _ when message.contains('email not confirmed') =>
          AuthErrorCode.emailNotConfirmed,
        _
            when message.contains('rate limit') ||
                message.contains('too many requests') ||
                status == 429 =>
          AuthErrorCode.rateLimited,
        _
            when message.contains('token has expired') ||
                message.contains('otp_expired') ||
                e.code == 'otp_expired' =>
          AuthErrorCode.invalidCode,
        _
            when message.contains('invalid email') ||
                message.contains('unable to validate email') =>
          AuthErrorCode.invalidEmail,
        _ => AuthErrorCode.unknown,
      };
      return tasky_exceptions.AuthException(e.message, code: code);
    }
    return tasky_exceptions.AuthException(e.toString());
  }
}
