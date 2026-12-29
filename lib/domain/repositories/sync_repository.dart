import 'package:tasky/core/enums/sync_status.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/sync_result.dart';

abstract interface class SyncRepository {
  Future<Result<SyncResult>> sync(String userId);

  Stream<SyncStatus> watchSyncStatus();
}
