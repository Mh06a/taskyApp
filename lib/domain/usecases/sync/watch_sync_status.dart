import 'package:tasky/core/enums/sync_status.dart';
import 'package:tasky/domain/repositories/sync_repository.dart';

final class WatchSyncStatus {
  const WatchSyncStatus(this._repository);

  final SyncRepository _repository;

  Stream<SyncStatus> call() => _repository.watchSyncStatus();
}
