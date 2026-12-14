import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/sync_result.dart';
import 'package:tasky/domain/repositories/sync_repository.dart';

final class SyncTasks {
  const SyncTasks(this._repository);

  final SyncRepository _repository;

  Future<Result<SyncResult>> call(String userId) {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Future.value(
        Err<SyncResult>(const ValidationFailure(ValidationError.invalidUserId)),
      );
    }
    return _repository.sync(cleanUserId);
  }
}
