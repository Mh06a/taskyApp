import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tasky/core/enums/auth_error_code.dart';
import 'package:tasky/core/enums/sync_status.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/guard.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/datasources/local/avatar_storage_data_source.dart';
import 'package:tasky/data/datasources/local/profile_local_data_source.dart';
import 'package:tasky/data/datasources/local/task_occurrences_local_data_source.dart';
import 'package:tasky/data/datasources/local/tasks_local_data_source.dart';
import 'package:tasky/data/datasources/remote/sync_remote_data_source.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/data/models/user_profile_model.dart';
import 'package:tasky/domain/entities/sync_result.dart';
import 'package:tasky/domain/repositories/sync_repository.dart';

final class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource, {
    required TaskOccurrencesLocalDataSource occurrencesLocalDataSource,
    required ProfileLocalDataSource profileLocalDataSource,
    required AvatarStorageDataSource avatarStorage,
  }) : _occurrencesLocalDataSource = occurrencesLocalDataSource,
       _profileLocalDataSource = profileLocalDataSource,
       _avatarStorage = avatarStorage;

  final TasksLocalDataSource _localDataSource;
  final SyncRemoteDataSource _remoteDataSource;
  final TaskOccurrencesLocalDataSource _occurrencesLocalDataSource;
  final ProfileLocalDataSource _profileLocalDataSource;
  final AvatarStorageDataSource _avatarStorage;

  final _syncStatusController = StreamController<SyncStatus>.broadcast();

  Future<Result<SyncResult>>? _inFlight;
  String? _inFlightUserId;

  @override
  Stream<SyncStatus> watchSyncStatus() async* {
    yield SyncStatus.idle;
    yield* _syncStatusController.stream;
  }

  @override
  Future<Result<SyncResult>> sync(String userId) async {
    final cleanUserId = userId.trim();
    final running = _inFlight;
    if (running != null) {
      if (_inFlightUserId == cleanUserId) return running;
      await running;
    }

    final future = _runSync(cleanUserId);
    _inFlight = future;
    _inFlightUserId = cleanUserId;
    try {
      return await future;
    } finally {
      if (identical(_inFlight, future)) {
        _inFlight = null;
        _inFlightUserId = null;
      }
    }
  }

  Future<Result<SyncResult>> _runSync(String userId) async {
    if (userId.isEmpty || userId == ProfileTable.guestUserId) {
      _syncStatusController.add(SyncStatus.error);
      return const Err(
        AuthFailure(
          code: AuthErrorCode.notSignedIn,
          message: 'Guest data cannot be synchronized to cloud.',
        ),
      );
    }

    if (!_remoteDataSource.isConfigured) {
      _syncStatusController.add(SyncStatus.error);
      return const Err(
        ConfigurationFailure(
          'Cloud sync is not configured. Missing supabase_url and supabase_publishable_key configuration.',
        ),
      );
    }

    final currentRemote = _remoteDataSource.getCurrentUser();
    if (currentRemote == null || currentRemote.id != userId) {
      _syncStatusController.add(SyncStatus.error);
      return const Err(
        AuthFailure(
          code: AuthErrorCode.notSignedIn,
          message: 'User ID mismatch or no active authenticated session.',
        ),
      );
    }

    _syncStatusController.add(SyncStatus.syncing);

    final result = await guard<SyncResult>(() async {
      var uploadedCount = 0;
      var downloadedCount = 0;

      // Tasks are reconciled by their stable task ID.
      final localTasks = await _localDataSource.getPendingSyncTasks(userId);
      final remoteTasks = await _remoteDataSource.fetchRemoteTasks(
        userId,
        null,
      );
      final localTasksById = {for (final task in localTasks) task.id: task};
      final remoteTasksById = {for (final task in remoteTasks) task.id: task};

      final tasksToPush = <TaskModel>[];
      final tasksToSaveLocally = <TaskModel>[];

      for (final local in localTasks) {
        final remote = remoteTasksById[local.id];
        if (remote == null) {
          tasksToPush.add(local);
          continue;
        }

        final winner = _reconcile<TaskModel>(
          local: local,
          remote: remote,
          localUpdated: local.updatedAt,
          remoteUpdated: remote.updatedAt,
          localContent: json.encode(local.toMap()),
          remoteContent: json.encode(remote.toMap()),
        );

        if (identical(winner, local)) {
          if (!_sameJson(local.toMap(), remote.toMap())) {
            tasksToPush.add(local);
          }
        } else if (!_sameJson(local.toMap(), remote.toMap())) {
          tasksToSaveLocally.add(remote);
        }
      }

      for (final remote in remoteTasks) {
        if (!localTasksById.containsKey(remote.id)) {
          tasksToSaveLocally.add(remote);
        }
      }

      if (tasksToPush.isNotEmpty) {
        uploadedCount += (await _remoteDataSource.pushTasks(
          userId,
          tasksToPush,
        )).length;
      }
      if (tasksToSaveLocally.isNotEmpty) {
        await _localDataSource.upsertTasks(userId, tasksToSaveLocally);
        downloadedCount += tasksToSaveLocally.length;
      }

      // An occurrence is logically identified by (parent task, calendar day).
      // Its row ID may differ between devices, so choose one deterministic ID
      // and write the same canonical record to both stores.
      final knownTaskIds = {...localTasksById.keys, ...remoteTasksById.keys};
      final localOccurrences = await _occurrencesLocalDataSource
          .getAllOccurrencesForUser(userId);
      final remoteOccurrences = await _remoteDataSource.fetchRemoteOccurrences(
        userId,
        null,
      );

      final localOccurrencesByKey = {
        for (final occurrence in localOccurrences)
          _occurrenceKey(occurrence): occurrence,
      };
      final remoteOccurrencesByKey = {
        for (final occurrence in remoteOccurrences)
          if (knownTaskIds.contains(occurrence.parentTaskId))
            _occurrenceKey(occurrence): occurrence,
      };

      final occurrencesToPush = <TaskOccurrenceModel>[];
      final occurrencesToSaveLocally = <TaskOccurrenceModel>[];

      for (final entry in localOccurrencesByKey.entries) {
        final local = entry.value;
        final remote = remoteOccurrencesByKey[entry.key];
        if (remote == null) {
          occurrencesToPush.add(local);
          continue;
        }

        final winner = _reconcile<TaskOccurrenceModel>(
          local: local,
          remote: remote,
          localUpdated: local.updatedAt,
          remoteUpdated: remote.updatedAt,
          localContent: json.encode(local.toMap()),
          remoteContent: json.encode(remote.toMap()),
        );

        final canonicalId = local.id.compareTo(remote.id) <= 0
            ? local.id
            : remote.id;
        final canonical = TaskOccurrenceModel.fromEntity(
          winner.copyWith(id: canonicalId),
        );

        if (!_sameJson(canonical.toMap(), local.toMap())) {
          occurrencesToSaveLocally.add(canonical);
        }
        if (!_sameJson(canonical.toMap(), remote.toMap())) {
          occurrencesToPush.add(canonical);
        }
      }

      for (final entry in remoteOccurrencesByKey.entries) {
        if (!localOccurrencesByKey.containsKey(entry.key)) {
          occurrencesToSaveLocally.add(entry.value);
        }
      }

      if (occurrencesToPush.isNotEmpty) {
        uploadedCount += (await _remoteDataSource.pushOccurrences(
          userId,
          occurrencesToPush,
        )).length;
      }
      for (final occurrence in occurrencesToSaveLocally) {
        await _occurrencesLocalDataSource.saveOccurrence(occurrence);
      }
      downloadedCount += occurrencesToSaveLocally.length;

      await _syncProfile(userId);

      return SyncResult(
        uploadedCount: uploadedCount,
        downloadedCount: downloadedCount,
        lastSyncedAt: DateTime.now(),
      );
    });

    return result.when(
      ok: (syncResult) {
        _syncStatusController.add(SyncStatus.success);
        return Ok(syncResult);
      },
      err: (failure) {
        _syncStatusController.add(SyncStatus.error);
        return Err(failure);
      },
    );
  }

  static String _occurrenceKey(TaskOccurrenceModel occurrence) {
    final date = occurrence.occurrenceDate;
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${occurrence.parentTaskId}|$year-$month-$day';
  }

  static bool _sameJson(
    Map<String, Object?> first,
    Map<String, Object?> second,
  ) {
    return json.encode(first) == json.encode(second);
  }

  Future<void> _syncProfile(String userId) async {
    final localProfile = await _profileLocalDataSource.getProfile(userId);
    final remoteProfile = await _remoteDataSource.fetchRemoteProfile(userId);

    if (localProfile == null && remoteProfile == null) return;

    if (remoteProfile == null) {
      await _pushLocalProfile(userId, localProfile!, previousRemotePath: null);
      return;
    }

    if (localProfile == null) {
      await _applyRemoteProfile(userId, null, remoteProfile);
      return;
    }

    final winner = _reconcile<UserProfileModel>(
      local: localProfile,
      remote: remoteProfile,
      localUpdated:
          localProfile.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      remoteUpdated:
          remoteProfile.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      localContent: json.encode(localProfile.toMap()),
      remoteContent: json.encode(remoteProfile.toMap()),
    );

    if (identical(winner, localProfile)) {
      await _pushLocalProfile(
        userId,
        localProfile,
        previousRemotePath: remoteProfile.avatarStoragePath,
      );
    } else {
      await _applyRemoteProfile(userId, localProfile, remoteProfile);
    }
  }

  Future<void> _pushLocalProfile(
    String userId,
    UserProfileModel profile, {
    required String? previousRemotePath,
  }) async {
    var toPush = profile;
    final localAvatarPath = profile.avatarPath;

    if (localAvatarPath != null) {
      final expectedStoragePath =
          '$userId/${p.posix.basename(localAvatarPath.replaceAll('\\', '/'))}';
      final currentStoragePath = profile.avatarStoragePath;
      final alreadyUploaded = currentStoragePath == expectedStoragePath;

      if (!alreadyUploaded) {
        try {
          final uploadedPath = await _remoteDataSource.uploadAvatar(
            userId,
            localAvatarPath,
          );
          if (uploadedPath != null) {
            if (!_isOwnedRemoteAvatarPath(userId, uploadedPath)) {
              throw const SyncException(
                'Avatar upload returned a storage path outside the current user folder.',
              );
            }
            toPush = UserProfileModel.fromEntity(
              profile.copyWith(avatarStoragePath: uploadedPath),
            );
            await _profileLocalDataSource.saveProfile(toPush);
          }
        } on SyncException {
          // Keep the local image. The next sync will retry the upload.
        } on NetworkException {
          // A network failure is not an avatar deletion; retry next sync.
        }
      }
    } else if (profile.avatarStoragePath != null) {
      // A null local path represents an intentional local removal only when
      // the profile is being pushed as the winning local profile.
      toPush = UserProfileModel.fromEntity(
        profile.copyWith(avatarStoragePath: null),
      );
    }

    await _remoteDataSource.pushProfile(toPush);

    final obsoletePaths = <String?>{
      previousRemotePath,
      profile.avatarStoragePath,
    }..remove(toPush.avatarStoragePath);

    for (final path in obsoletePaths.whereType<String>()) {
      if (!_isOwnedRemoteAvatarPath(userId, path)) continue;
      try {
        await _remoteDataSource.deleteAvatar(path);
      } on SyncException {
        // Orphaned files are harmless; cleanup is best effort.
      } on NetworkException {
        // Retry is not required for profile correctness.
      }
    }
  }

  Future<void> _applyRemoteProfile(
    String userId,
    UserProfileModel? local,
    UserProfileModel remote,
  ) async {
    final remotePath = remote.avatarStoragePath;
    String? resolvedLocalAvatarPath;

    if (remotePath != null) {
      if (!_isOwnedRemoteAvatarPath(userId, remotePath)) {
        throw const SyncException(
          'Remote avatar path does not belong to the authenticated user.',
        );
      }

      final localAlreadyMatches =
          local != null &&
          local.avatarPath != null &&
          local.avatarStoragePath == remotePath;

      if (localAlreadyMatches) {
        resolvedLocalAvatarPath = local.avatarPath;
      } else {
        // Do not save the remote profile when its image cannot be downloaded.
        // Otherwise the next sync could mistake the missing local file for a
        // user-requested deletion and remove the cloud image.
        final bytes = await _remoteDataSource.downloadAvatar(remotePath);
        if (bytes == null || bytes.isEmpty) {
          throw const NetworkException(
            'Remote avatar download returned no image data.',
          );
        }
        resolvedLocalAvatarPath = await _avatarStorage.saveAvatarBytes(
          bytes,
          p.posix.extension(remotePath),
        );
      }
    }

    final updatedProfile = UserProfileModel.fromEntity(
      remote.copyWith(
        avatarPath: resolvedLocalAvatarPath,
        avatarStoragePath: remotePath,
        email: local?.email,
        isGuest: false,
      ),
    );
    await _profileLocalDataSource.saveProfile(updatedProfile);

    final oldLocalAvatarPath = local?.avatarPath;
    if (oldLocalAvatarPath != null &&
        oldLocalAvatarPath != resolvedLocalAvatarPath) {
      try {
        await _avatarStorage.deleteIfOwned(oldLocalAvatarPath);
      } on FileSystemException {
        // Removing an obsolete local file is best effort.
      }
    }
  }

  bool _isOwnedRemoteAvatarPath(String userId, String storagePath) {
    final normalized = p.posix.normalize(storagePath);
    if (normalized.startsWith('/') || normalized.startsWith('../')) {
      return false;
    }
    final segments = normalized.split('/');
    return segments.length == 2 &&
        segments.first == userId &&
        segments.last.isNotEmpty &&
        segments.last != '.' &&
        segments.last != '..';
  }

  T _reconcile<T>({
    required T local,
    required T remote,
    required DateTime localUpdated,
    required DateTime remoteUpdated,
    required String localContent,
    required String remoteContent,
  }) {
    if (localUpdated.isAfter(remoteUpdated)) return local;
    if (remoteUpdated.isAfter(localUpdated)) return remote;
    return localContent.compareTo(remoteContent) >= 0 ? local : remote;
  }
}
