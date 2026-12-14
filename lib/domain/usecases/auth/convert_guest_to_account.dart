import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/auth_result.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class ConvertGuestToAccount {
  const ConvertGuestToAccount(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthResult>> call({
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim();
    final error =
        Validators.email(cleanEmail) ?? Validators.newPassword(password);
    if (error != null) {
      return Future.value(Err<AuthResult>(ValidationFailure(error)));
    }

    return _repository.convertGuestToAccount(
      email: cleanEmail,
      password: password,
    );
  }
}
