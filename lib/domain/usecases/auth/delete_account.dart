import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

/// Deletes the signed-in account and everything it stored in the cloud.
final class DeleteAccount {
  const DeleteAccount(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.deleteAccount();
}
