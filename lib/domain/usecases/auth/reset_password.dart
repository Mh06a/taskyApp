import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

/// Sets a new password with the emailed code and ends every open session.
final class ResetPassword {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({
    required String email,
    required String code,
    required String newPassword,
  }) {
    final cleanEmail = email.trim();
    final cleanCode = code.trim();
    final error =
        Validators.email(cleanEmail) ??
        Validators.resetCode(cleanCode) ??
        Validators.newPassword(newPassword);
    if (error != null) {
      return Future.value(Err<void>(ValidationFailure(error)));
    }
    return _repository.resetPassword(
      email: cleanEmail,
      code: cleanCode,
      newPassword: newPassword,
    );
  }
}
