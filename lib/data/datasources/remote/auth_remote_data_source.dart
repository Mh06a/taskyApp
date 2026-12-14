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

  Future<void> signOut();
}
