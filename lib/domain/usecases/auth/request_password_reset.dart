import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

/// Emails a one-time code for choosing a new password.
final class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(String email) {
    final cleanEmail = email.trim();
    final error = Validators.email(cleanEmail);
    if (error != null) {
      return Future.value(Err<void>(ValidationFailure(error)));
    }
    return _repository.requestPasswordReset(cleanEmail);
  }
}
