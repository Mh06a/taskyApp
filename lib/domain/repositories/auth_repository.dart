import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/auth_result.dart';
import 'package:tasky/domain/entities/user.dart';

abstract interface class AuthRepository {
  /// Returns the current active user, or null if unauthenticated.
  Future<Result<User?>> getCurrentUser();

  Stream<Result<User?>> watchAuthState();

  Future<Result<User>> signInAsGuest();

  Future<Result<AuthResult>> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  });

  Future<Result<AuthResult>> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  });

  Future<Result<AuthResult>> convertGuestToAccount({
    required String email,
    required String password,
  });

  Future<Result<void>> signOut({bool everywhere = false});

  Future<Result<void>> requestPasswordReset(String email);

  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<Result<void>> deleteAccount();
}
