import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class ConvertGuestToAccount {
  const ConvertGuestToAccount(this._repository);

  final AuthRepository _repository;

  Future<Result<User>> call({
    required String email,
    required String password,
  }) =>
      _repository.convertGuestToAccount(
        email: email,
        password: password,
      );
}
