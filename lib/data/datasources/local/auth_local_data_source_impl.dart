import 'dart:async';

import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/data/constants/task_occurrences_table.dart';
import 'package:tasky/data/constants/tasks_table.dart';
import 'package:tasky/data/datasources/local/auth_local_data_source.dart';
import 'package:tasky/data/datasources/remote/auth_remote_data_source.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/data/services/database_service.dart';
import 'package:tasky/data/services/preferences_manager.dart';
import 'package:tasky/domain/entities/auth_result.dart';

/// Source of truth for "who is the active user".
///
/// The remote session (when Supabase is configured) decides whether a user is
/// signed in. No remote session means the guest user. The state is always a
/// real [UserModel]; the stream never emits `null`.
final class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(
    this._preferences,
    this._databaseService, [
    AuthRemoteDataSource? remoteDataSource,
  ]) : _remoteDataSource = remoteDataSource;

  final PreferencesManager _preferences;
  final DatabaseService _databaseService;
  final AuthRemoteDataSource? _remoteDataSource;

  static const String _guestCreatedAtKey = 'guest_created_at_ms';
  final _authController = StreamController<UserModel>.broadcast();

  /// While an explicit sign-in / sign-up / sign-out is running, remote session
  /// events are ignored: the operation publishes the final state itself, after
  /// the local data has been moved. Without this the app would briefly see the
  /// new user before the guest data was merged.
  bool _authOperationInProgress = false;

  DateTime _getGuestCreatedAt() {
    var ms = _preferences.getInt(_guestCreatedAtKey);
    if (ms == null) {
      ms = DateTime.now().millisecondsSinceEpoch;
      _preferences.setInt(_guestCreatedAtKey, ms);
    }
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  UserModel _guestUser() => UserModel(
    id: ProfileTable.guestUserId,
    isGuest: true,
    createdAt: _getGuestCreatedAt(),
  );

  AuthRemoteDataSource? get _configuredRemote {
    final remote = _remoteDataSource;
    return (remote != null && remote.isConfigured) ? remote : null;
  }

  AuthRemoteDataSource _requireRemote() {
    final remote = _configuredRemote;
    if (remote == null) {
      throw const ConfigurationException(
        'Supabase authentication is not configured. Missing credentials.',
      );
    }
    return remote;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final remoteUser = _configuredRemote?.getCurrentUser();
    return remoteUser ?? _guestUser();
  }

  @override
  Stream<UserModel?> watchAuthState() async* {
    yield await getCurrentUser();

    final remote = _configuredRemote;
    final remoteStream = remote == null
        ? const Stream<UserModel?>.empty()
        : remote.watchAuthState().where((_) => !_authOperationInProgress);

    final merged = StreamController<UserModel>();
    final subscriptions = <StreamSubscription<Object?>>[];

    merged.onListen = () {
      subscriptions.add(_authController.stream.listen(merged.add));
      subscriptions.add(
        remoteStream.listen(
          (user) => merged.add(user ?? _guestUser()),
          onError: merged.addError,
        ),
      );
    };
    merged.onCancel = () async {
      for (final s in subscriptions) {
        await s.cancel();
      }
    };

    yield* merged.stream;
  }

  @override
  Future<UserModel> signInAsGuest() async {
    return _runAuthOperation(() async {
      final remote = _configuredRemote;
      if (remote != null && remote.getCurrentUser() != null) {
        await remote.signOut();
      }
      final guest = _guestUser();
      _authController.add(guest);
      return guest;
    });
  }

  @override
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) async {
    final remote = _requireRemote();
    return _runAuthOperation(() async {
      final user = await remote.signInWithEmail(
        email: email,
        password: password,
      );
      return _completeSignIn(remote, user, guestDataStrategy);
    });
  }

  @override
  Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    required GuestDataMergeStrategy guestDataStrategy,
  }) async {
    final remote = _requireRemote();
    return _runAuthOperation(() async {
      final result = await remote.signUpWithEmail(
        email: email,
        password: password,
      );
      if (result.isPendingConfirmation) {
        return EmailConfirmationRequired(result.user.toEntity());
      }
      return _completeSignIn(remote, result.user, guestDataStrategy);
    });
  }

  @override
  Future<AuthResult> convertGuestToAccount({
    required String email,
    required String password,
  }) async {
    return signUpWithEmail(
      email: email,
      password: password,
      guestDataStrategy: GuestDataMergeStrategy.merge,
    );
  }

  @override
  Future<void> requestPasswordReset(String email) =>
      _requireRemote().requestPasswordReset(email);

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    final remote = _requireRemote();
    return _runAuthOperation(
      () => remote.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    );
  }

  @override
  Future<void> deleteAccount() {
    final remote = _requireRemote();
    return _runAuthOperation(() async {
      await remote.deleteAccount();
      _authController.add(_guestUser());
    });
  }

  @override
  Future<void> signOut({bool everywhere = false}) async {
    return _runAuthOperation(() async {
      final remote = _configuredRemote;
      if (remote != null) {
        // Must surface: the user believes the other devices are signed out.
        // This device stays signed in, so they can try again.
        if (everywhere) await remote.signOutOtherDevices();
        try {
          await remote.signOut();
        } catch (_) {
          // If the session is already gone locally there is nothing to undo;
          // otherwise the user is still signed in and the error must surface.
          if (remote.getCurrentUser() != null) rethrow;
        }
      }
      _authController.add(_guestUser());
    });
  }

  Future<T> _runAuthOperation<T>(Future<T> Function() action) async {
    _authOperationInProgress = true;
    try {
      return await action();
    } finally {
      _authOperationInProgress = false;
    }
  }

  /// Moves the guest data according to [strategy] and publishes the new user.
  /// If moving the data fails the remote session is closed again, so the app
  /// never ends up signed in to an account whose local data was not prepared.
  Future<AuthResult> _completeSignIn(
    AuthRemoteDataSource remote,
    UserModel user,
    GuestDataMergeStrategy strategy,
  ) async {
    try {
      await _handleGuestDataStrategy(strategy, newUserId: user.id);
    } catch (_) {
      try {
        await remote.signOut();
      } catch (_) {
        // Best effort; the original failure is what matters to the caller.
      }
      rethrow;
    }
    _authController.add(user);
    return AuthSuccess(user.toEntity());
  }

  static const String _visibleGuestOccurrences =
      '${TaskOccurrencesTable.userId} = ? AND '
      '${TaskOccurrencesTable.parentTaskId} IN ('
      'SELECT ${TasksTable.id} FROM ${TasksTable.name} '
      'WHERE ${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0)';

  Future<void> _handleGuestDataStrategy(
    GuestDataMergeStrategy strategy, {
    required String newUserId,
  }) async {
    final db = await _databaseService.database;

    await db.transaction((txn) async {
      switch (strategy) {
        case GuestDataMergeStrategy.merge:
          // Conflict preflight: Check if any guest task ID conflicts with an existing account task ID
          //
          // Deleted guest tasks are invisible in the app, so the user never
          // agreed to move them. They stay with the guest.
          final guestTasks = await txn.query(
            TasksTable.name,
            where: '${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0',
            whereArgs: [ProfileTable.guestUserId],
          );

          for (final gTask in guestTasks) {
            final taskId = gTask[TasksTable.id] as String;
            final existingAccountTask = await txn.query(
              TasksTable.name,
              where: '${TasksTable.id} = ? AND ${TasksTable.userId} = ?',
              whereArgs: [taskId, newUserId],
              limit: 1,
            );

            if (existingAccountTask.isNotEmpty) {
              throw StorageException(
                'Merge failed: Guest task $taskId conflicts with existing account task.',
              );
            }
          }

          // Conflict preflight: Check occurrences
          final guestOccurrences = await txn.query(
            TaskOccurrencesTable.name,
            where: _visibleGuestOccurrences,
            whereArgs: [ProfileTable.guestUserId, ProfileTable.guestUserId],
          );

          for (final guestOccurrence in guestOccurrences) {
            final occurrenceId =
                guestOccurrence[TaskOccurrencesTable.id] as String;
            final parentTaskId =
                guestOccurrence[TaskOccurrencesTable.parentTaskId] as String;
            final occurrenceDate =
                guestOccurrence[TaskOccurrencesTable.occurrenceDate] as int;

            final accountOccurrenceById = await txn.query(
              TaskOccurrencesTable.name,
              where:
                  '${TaskOccurrencesTable.id} = ? AND ${TaskOccurrencesTable.userId} = ?',
              whereArgs: [occurrenceId, newUserId],
              limit: 1,
            );
            if (accountOccurrenceById.isNotEmpty) {
              throw StorageException(
                'Merge failed: Guest occurrence $occurrenceId conflicts with an account occurrence ID.',
              );
            }

            // The database also enforces this logical identity independently
            // of the occurrence ID. Check it before changing any owner IDs.
            final accountOccurrenceByDate = await txn.query(
              TaskOccurrencesTable.name,
              where:
                  '${TaskOccurrencesTable.parentTaskId} = ? AND ${TaskOccurrencesTable.occurrenceDate} = ? AND ${TaskOccurrencesTable.userId} = ?',
              whereArgs: [parentTaskId, occurrenceDate, newUserId],
              limit: 1,
            );
            if (accountOccurrenceByDate.isNotEmpty) {
              throw StorageException(
                'Merge failed: Guest occurrence for task $parentTaskId on $occurrenceDate conflicts with an account occurrence.',
              );
            }
          }

          // Transfer tasks and occurrences
          // Occurrences first: the filter looks at the owner of their tasks.
          await txn.update(
            TaskOccurrencesTable.name,
            {TaskOccurrencesTable.userId: newUserId},
            where: _visibleGuestOccurrences,
            whereArgs: [ProfileTable.guestUserId, ProfileTable.guestUserId],
          );
          await txn.update(
            TasksTable.name,
            {TasksTable.userId: newUserId},
            where: '${TasksTable.userId} = ? AND ${TasksTable.isDeleted} = 0',
            whereArgs: [ProfileTable.guestUserId],
          );

          // Handle Profile field-by-field merge
          final guestProfiles = await txn.query(
            ProfileTable.name,
            where: '${ProfileTable.userId} = ?',
            whereArgs: [ProfileTable.guestUserId],
            limit: 1,
          );

          final existingAccountProfiles = await txn.query(
            ProfileTable.name,
            where: '${ProfileTable.userId} = ?',
            whereArgs: [newUserId],
            limit: 1,
          );

          if (existingAccountProfiles.isNotEmpty && guestProfiles.isNotEmpty) {
            final acc = existingAccountProfiles.first;
            final gst = guestProfiles.first;

            final accName = (acc[ProfileTable.userName] as String?) ?? '';
            final gstName = (gst[ProfileTable.userName] as String?) ?? '';
            final mergedName = accName.trim().isNotEmpty ? accName : gstName;

            final accQuote = (acc[ProfileTable.quote] as String?) ?? '';
            final gstQuote = (gst[ProfileTable.quote] as String?) ?? '';
            final mergedQuote = accQuote.trim().isNotEmpty
                ? accQuote
                : gstQuote;

            final accFile = acc[ProfileTable.avatarFile] as String?;
            final gstFile = gst[ProfileTable.avatarFile] as String?;
            final accStorage = acc[ProfileTable.avatarStoragePath] as String?;
            final gstStorage = gst[ProfileTable.avatarStoragePath] as String?;

            // Keep the local file and its remote object path from the same
            // profile source. Combining them independently can associate one
            // user's local image with another image's cloud path.
            final String? mergedFile;
            final String? mergedStorage;
            if (accFile != null && accFile.trim().isNotEmpty) {
              mergedFile = accFile;
              mergedStorage = accStorage;
            } else if (gstFile != null && gstFile.trim().isNotEmpty) {
              mergedFile = gstFile;
              mergedStorage = gstStorage;
            } else {
              mergedFile = null;
              mergedStorage = accStorage != null && accStorage.trim().isNotEmpty
                  ? accStorage
                  : gstStorage;
            }

            await txn.update(
              ProfileTable.name,
              {
                ProfileTable.userName: mergedName,
                ProfileTable.quote: mergedQuote,
                ProfileTable.avatarFile: mergedFile,
                ProfileTable.avatarStoragePath: mergedStorage,
                ProfileTable.isGuest: 0,
                ProfileTable.updatedAt: DateTime.now().millisecondsSinceEpoch,
              },
              where: '${ProfileTable.userId} = ?',
              whereArgs: [newUserId],
            );

            await txn.delete(
              ProfileTable.name,
              where: '${ProfileTable.userId} = ?',
              whereArgs: [ProfileTable.guestUserId],
            );
          } else if (guestProfiles.isNotEmpty) {
            await txn.update(
              ProfileTable.name,
              {ProfileTable.userId: newUserId, ProfileTable.isGuest: 0},
              where: '${ProfileTable.userId} = ?',
              whereArgs: [ProfileTable.guestUserId],
            );
          }
          break;

        case GuestDataMergeStrategy.keepSeparate:
          break;

        case GuestDataMergeStrategy.discard:
          await txn.delete(
            TasksTable.name,
            where: '${TasksTable.userId} = ?',
            whereArgs: [ProfileTable.guestUserId],
          );
          await txn.delete(
            TaskOccurrencesTable.name,
            where: '${TaskOccurrencesTable.userId} = ?',
            whereArgs: [ProfileTable.guestUserId],
          );
          await txn.delete(
            ProfileTable.name,
            where: '${ProfileTable.userId} = ?',
            whereArgs: [ProfileTable.guestUserId],
          );
          break;
      }
    });
  }
}
