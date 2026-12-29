import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/domain/entities/auth_result.dart';

abstract interface class AuthLocalDataSource {
  Future<UserModel?> getCurrentUser();

  Stream<UserModel?> watchAuthState();

  Future<UserModel> signInAsGuest();

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  });

  Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  });

  Future<AuthResult> convertGuestToAccount({
    required String email,
    required String password,
  });

  Future<void> signOut({bool everywhere = false});

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> deleteAccount();
}
