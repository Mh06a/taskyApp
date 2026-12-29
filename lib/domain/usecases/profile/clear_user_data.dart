import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/user_data_repository.dart';

/// Clears all local user-owned data for [userId] atomically through a single repository operation.
final class ClearUserData {
  const ClearUserData(this._repository);

  final UserDataRepository _repository;

  Future<Result<void>> call(String userId) =>
      _repository.clearAllUserData(userId);
}
