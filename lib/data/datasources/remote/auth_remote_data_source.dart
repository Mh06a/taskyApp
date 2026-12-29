import 'package:tasky/data/models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  bool get isConfigured;

  UserModel? getCurrentUser();

  Stream<UserModel?> watchAuthState();

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<({UserModel user, bool isPendingConfirmation})> signUpWithEmail({
    required String email,
    required String password,
  });

  /// Signs out this device only.
  Future<void> signOut();

  /// Revokes the sessions of every other device; this one stays signed in.
  Future<void> signOutOtherDevices();

  /// Emails a one-time code to [email].
  Future<void> requestPasswordReset(String email);

  /// Sets a new password with the emailed [code] and ends every session.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  /// Deletes the signed-in account and its cloud data for good.
  Future<void> deleteAccount();
}
