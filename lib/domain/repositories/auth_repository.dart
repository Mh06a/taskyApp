import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';

abstract interface class AuthRepository {
  /// Returns the current active user, or null if unauthenticated.
  Future<Result<User?>> getCurrentUser();

  Stream<Result<User?>> watchAuthState();

  Future<Result<User>> signInAsGuest();

  Future<Result<User>> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  });

  Future<Result<User>> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  });

  Future<Result<User>> convertGuestToAccount({
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();
}
