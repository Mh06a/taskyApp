import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class SignUpWithEmail {
  const SignUpWithEmail(this._repository);

  final AuthRepository _repository;

  Future<Result<User>> call({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) =>
      _repository.signUpWithEmail(
        email: email,
        password: password,
        guestDataStrategy: guestDataStrategy,
      );
}
