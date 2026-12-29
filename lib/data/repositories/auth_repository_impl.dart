import 'dart:async';

import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/utils/guard.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/data/datasources/local/auth_local_data_source.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/domain/entities/auth_result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final AuthLocalDataSource _dataSource;

  @override
  Future<Result<User?>> getCurrentUser() {
    return guard<User?>(() async {
      final model = await _dataSource.getCurrentUser();
      return model?.toEntity();
    });
  }

  @override
  Stream<Result<User?>> watchAuthState() {
    return _dataSource.watchAuthState().transform(
      StreamTransformer<UserModel?, Result<User?>>.fromHandlers(
        handleData: (model, sink) => sink.add(Ok<User?>(model?.toEntity())),
        handleError: (error, stackTrace, sink) =>
            sink.add(Err<User?>(mapErrorToFailure(error))),
      ),
    );
  }

  @override
  Future<Result<User>> signInAsGuest() {
    return guard<User>(() async {
      final model = await _dataSource.signInAsGuest();
      return model.toEntity();
    });
  }

  @override
  Future<Result<AuthResult>> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) {
    return guard<AuthResult>(
      () => _dataSource.signInWithEmail(
        email: email,
        password: password,
        guestDataStrategy: guestDataStrategy,
      ),
    );
  }

  @override
  Future<Result<AuthResult>> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) {
    return guard<AuthResult>(
      () => _dataSource.signUpWithEmail(
        email: email,
        password: password,
        guestDataStrategy: guestDataStrategy,
      ),
    );
  }

  @override
  Future<Result<AuthResult>> convertGuestToAccount({
    required String email,
    required String password,
  }) {
    return guard<AuthResult>(
      () => _dataSource.convertGuestToAccount(email: email, password: password),
    );
  }

  @override
  Future<Result<void>> signOut({bool everywhere = false}) {
    return guard<void>(() => _dataSource.signOut(everywhere: everywhere));
  }

  @override
  Future<Result<void>> requestPasswordReset(String email) {
    return guard<void>(() => _dataSource.requestPasswordReset(email));
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return guard<void>(
      () => _dataSource.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    );
  }

  @override
  Future<Result<void>> deleteAccount() {
    return guard<void>(_dataSource.deleteAccount);
  }
}
