import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/sync_result.dart';
import 'package:tasky/domain/repositories/sync_repository.dart';

final class SyncTasks {
  const SyncTasks(this._repository);

  final SyncRepository _repository;

  Future<Result<SyncResult>> call(String userId) => _repository.sync(userId);
}
