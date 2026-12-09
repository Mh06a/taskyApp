import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class SignInAsGuest {
  const SignInAsGuest(this._repository);

  final AuthRepository _repository;

  Future<Result<User>> call() => _repository.signInAsGuest();
}
