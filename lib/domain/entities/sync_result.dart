import 'package:equatable/equatable.dart';

class SyncResult extends Equatable {
  const SyncResult({
    required this.uploadedCount,
    required this.downloadedCount,
    required this.lastSyncedAt,
  });

  final int uploadedCount;
  final int downloadedCount;
  final DateTime lastSyncedAt;

  @override
  List<Object?> get props => [uploadedCount, downloadedCount, lastSyncedAt];

  @override
  String toString() =>
      'SyncResult(uploaded: $uploadedCount, downloaded: $downloadedCount, at: $lastSyncedAt)';
}
