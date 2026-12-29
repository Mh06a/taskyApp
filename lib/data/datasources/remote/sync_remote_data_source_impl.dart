import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:tasky/core/errors/exceptions.dart' as tasky_exceptions;
import 'package:tasky/data/datasources/remote/sync_remote_data_source.dart';
import 'package:tasky/data/models/recurrence_rule_model.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/data/models/user_profile_model.dart';
import 'package:tasky/data/services/supabase_service.dart';

final class SyncRemoteDataSourceImpl implements SyncRemoteDataSource {
  SyncRemoteDataSourceImpl([SupabaseService? supabaseService])
    : _supabaseService = supabaseService ?? SupabaseService();

  final SupabaseService _supabaseService;

  static const String _avatarBucket = 'tasky-avatars';

  @override
  bool get isConfigured => _supabaseService.isConfigured;

  sb.SupabaseClient? get _client => _supabaseService.client;

  void _verifyConfigured() {
    if (!isConfigured || _client == null) {
      throw const tasky_exceptions.ConfigurationException(
        'Cloud sync is not configured. Missing supabase_url and supabase_anon_key configuration.',
      );
    }
  }

  static const int _pageSize = 1000;

  /// Connection problems become [tasky_exceptions.NetworkException] so the UI
  /// can say "no connection"; everything else is a [tasky_exceptions.SyncException].
  Never _fail(String operation, Object e) {
    if (e is tasky_exceptions.ConfigurationException ||
        e is tasky_exceptions.StorageException) {
      throw e;
    }
    if (e is SocketException ||
        e is TimeoutException ||
        e is HttpException ||
        e is sb.AuthRetryableFetchException) {
      throw tasky_exceptions.NetworkException('$operation: $e');
    }
    final detail = switch (e) {
      sb.PostgrestException() => e.message,
      sb.StorageException() => e.message,
      _ => e.toString(),
    };
    throw tasky_exceptions.SyncException('$operation: $detail');
  }

  @override
  UserModel? getCurrentUser() {
    final client = _client;
    if (client == null || !isConfigured) return null;

    final session = client.auth.currentSession;
    final user = client.auth.currentUser ?? session?.user;
    if (user == null || session == null) return null;

    return UserModel(
      id: user.id,
      email: user.email,
      isGuest: false,
      createdAt: DateTime.parse(user.createdAt),
    );
  }

  @override
  Future<List<TaskModel>> pushTasks(
    String userId,
    List<TaskModel> localTasks,
  ) async {
    _verifyConfigured();
    if (localTasks.isEmpty) return const [];

    final payload = localTasks.map((t) => _taskToRemoteMap(t, userId)).toList();

    try {
      await _client!.from('tasks').upsert(payload);
      return localTasks;
    } catch (e) {
      _fail('Remote push tasks failed', e);
    }
  }

  @override
  Future<List<TaskModel>> fetchRemoteTasks(
    String userId,
    DateTime? lastSyncedAt,
  ) async {
    _verifyConfigured();

    try {
      final rows = await _fetchAllPages('tasks', userId, lastSyncedAt);
      return rows.map(_taskFromRemoteMap).toList();
    } catch (e) {
      _fail('Remote fetch tasks failed', e);
    }
  }

  @override
  Future<List<TaskOccurrenceModel>> pushOccurrences(
    String userId,
    List<TaskOccurrenceModel> localOccurrences,
  ) async {
    _verifyConfigured();
    if (localOccurrences.isEmpty) return const [];

    final payload = localOccurrences
        .map((o) => _occurrenceToRemoteMap(o, userId))
        .toList();

    try {
      await _client!
          .from('task_occurrences')
          .upsert(payload, onConflict: 'parent_task_id, occurrence_date');
      return localOccurrences;
    } catch (e) {
      _fail('Remote push occurrences failed', e);
    }
  }

  @override
  Future<List<TaskOccurrenceModel>> fetchRemoteOccurrences(
    String userId,
    DateTime? lastSyncedAt,
  ) async {
    _verifyConfigured();

    try {
      final rows = await _fetchAllPages(
        'task_occurrences',
        userId,
        lastSyncedAt,
      );
      return rows.map(_occurrenceFromRemoteMap).toList();
    } catch (e) {
      _fail('Remote fetch occurrences failed', e);
    }
  }

  @override
  Future<UserProfileModel?> pushProfile(UserProfileModel profile) async {
    _verifyConfigured();

    final map = _profileToRemoteMap(profile);
    try {
      await _client!.from('profiles').upsert(map);
      return profile;
    } catch (e) {
      _fail('Remote push profile failed', e);
    }
  }

  @override
  Future<UserProfileModel?> fetchRemoteProfile(String userId) async {
    _verifyConfigured();

    try {
      final rows =
          await _client!
                  .from('profiles')
                  .select()
                  .eq('user_id', userId)
                  .limit(1)
              as List<dynamic>;

      if (rows.isEmpty) return null;
      return _profileFromRemoteMap(rows.first as Map<String, dynamic>);
    } catch (e) {
      _fail('Remote fetch profile failed', e);
    }
  }

  @override
  Future<String?> uploadAvatar(String userId, String filePath) async {
    _verifyConfigured();
    final file = File(filePath);
    if (!await file.exists()) {
      throw const tasky_exceptions.StorageException(
        'Avatar file does not exist.',
      );
    }

    final fileName = p.basename(filePath);
    final storagePath = '$userId/$fileName';

    try {
      await _client!.storage
          .from(_avatarBucket)
          .upload(
            storagePath,
            file,
            fileOptions: const sb.FileOptions(upsert: true),
          );
      return storagePath;
    } catch (e) {
      _fail('Avatar storage upload failed', e);
    }
  }

  @override
  Future<Uint8List?> downloadAvatar(String storagePath) async {
    _verifyConfigured();
    try {
      final bytes = await _client!.storage
          .from(_avatarBucket)
          .download(storagePath);
      return bytes;
    } catch (e) {
      _fail('Avatar storage download failed', e);
    }
  }

  @override
  Future<void> deleteAvatar(String storagePath) async {
    _verifyConfigured();
    try {
      await _client!.storage.from(_avatarBucket).remove([storagePath]);
    } catch (e) {
      _fail('Avatar storage deletion failed', e);
    }
  }

  /// Reads every row of [table] for [userId], page by page. The server caps a
  /// single response (1000 rows by default), so a single query would silently
  /// drop the rest. Ordering by id keeps pages stable.
  Future<List<Map<String, dynamic>>> _fetchAllPages(
    String table,
    String userId,
    DateTime? since,
  ) async {
    final all = <Map<String, dynamic>>[];
    var from = 0;
    while (true) {
      var query = _client!.from(table).select().eq('user_id', userId);
      if (since != null) {
        query = query.gt('updated_at', since.toUtc().toIso8601String());
      }
      final page =
          await query.order('id').range(from, from + _pageSize - 1)
              as List<dynamic>;
      all.addAll(page.cast<Map<String, dynamic>>());
      if (page.length < _pageSize) return all;
      from += _pageSize;
    }
  }

  Map<String, dynamic> _taskToRemoteMap(TaskModel task, String userId) {
    final ruleMap = task.recurrenceRule != null
        ? RecurrenceRuleModel.fromEntity(task.recurrenceRule!).toJson()
        : null;

    final String? dueDateStr;
    if (task.dueDate == null) {
      dueDateStr = null;
    } else if (task.hasDueTime) {
      dueDateStr = task.dueDate!.toUtc().toIso8601String();
    } else {
      final d = task.dueDate!;
      dueDateStr =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    return {
      'id': task.id,
      'user_id': userId,
      'title': task.title,
      'description': task.description,
      'is_important': task.isImportant,
      'due_date': dueDateStr,
      'has_due_time': task.hasDueTime,
      'created_at': task.createdAt.toUtc().toIso8601String(),
      'updated_at': task.updatedAt.toUtc().toIso8601String(),
      'completed_at': task.completedAt?.toUtc().toIso8601String(),
      'recurrence_rule': ruleMap,
      'is_deleted': task.isDeleted,
      'deleted_at': task.deletedAt?.toUtc().toIso8601String(),
    };
  }

  TaskModel _taskFromRemoteMap(Map<String, dynamic> map) {
    final hasDueTime =
        (map['has_due_time'] == true || map['has_due_time'] == 1);
    final rawDueDate = map['due_date'] as String?;
    final DateTime? dueDate;
    if (rawDueDate == null) {
      dueDate = null;
    } else if (hasDueTime || rawDueDate.contains('T')) {
      dueDate = DateTime.parse(rawDueDate).toLocal();
    } else {
      final parts = rawDueDate.split('-');
      dueDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    }

    final createdAt = DateTime.parse(map['created_at'] as String).toLocal();
    final updatedAt = map['updated_at'] != null
        ? DateTime.parse(map['updated_at'] as String).toLocal()
        : createdAt;
    final completedAt = map['completed_at'] != null
        ? DateTime.parse(map['completed_at'] as String).toLocal()
        : null;
    final deletedAt = map['deleted_at'] != null
        ? DateTime.parse(map['deleted_at'] as String).toLocal()
        : null;

    final ruleRaw = map['recurrence_rule'];
    final String? ruleString;
    if (ruleRaw is Map) {
      ruleString = json.encode(ruleRaw);
    } else if (ruleRaw is String) {
      ruleString = ruleRaw;
    } else {
      ruleString = null;
    }

    final localMap = <String, Object?>{
      'id': map['id'],
      'user_id': map['user_id'],
      'title': map['title'],
      'description': map['description'] ?? '',
      'is_important': (map['is_important'] == true || map['is_important'] == 1)
          ? 1
          : 0,
      'due_date': dueDate?.millisecondsSinceEpoch,
      'has_due_time': hasDueTime ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'completed_at': completedAt?.millisecondsSinceEpoch,
      'recurrence_rule': ruleString,
      'is_deleted': (map['is_deleted'] == true || map['is_deleted'] == 1)
          ? 1
          : 0,
      'deleted_at': deletedAt?.millisecondsSinceEpoch,
    };

    return TaskModel.fromMap(localMap);
  }

  Map<String, dynamic> _occurrenceToRemoteMap(
    TaskOccurrenceModel occ,
    String userId,
  ) {
    final d = occ.occurrenceDate;
    final dateOnlyStr =
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    return {
      'id': occ.id,
      'parent_task_id': occ.parentTaskId,
      'user_id': userId,
      'occurrence_date': dateOnlyStr,
      'completed_at': occ.completedAt?.toUtc().toIso8601String(),
      'updated_at': occ.updatedAt.toUtc().toIso8601String(),
      'is_deleted': occ.isDeleted,
    };
  }

  TaskOccurrenceModel _occurrenceFromRemoteMap(Map<String, dynamic> map) {
    final rawOccDate = map['occurrence_date'] as String;
    final DateTime occDate;
    if (rawOccDate.contains('T')) {
      final parsed = DateTime.parse(rawOccDate);
      occDate = DateTime(parsed.year, parsed.month, parsed.day);
    } else {
      final parts = rawOccDate.split('-');
      occDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    }

    final updatedAt = DateTime.parse(map['updated_at'] as String).toLocal();
    final completedAt = map['completed_at'] != null
        ? DateTime.parse(map['completed_at'] as String).toLocal()
        : null;

    final localMap = <String, Object?>{
      'id': map['id'],
      'parent_task_id': map['parent_task_id'],
      'user_id': map['user_id'],
      'occurrence_date': occDate.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'completed_at': completedAt?.millisecondsSinceEpoch,
      'is_deleted': (map['is_deleted'] == true || map['is_deleted'] == 1)
          ? 1
          : 0,
    };

    return TaskOccurrenceModel.fromMap(localMap);
  }

  Map<String, dynamic> _profileToRemoteMap(UserProfileModel profile) {
    return {
      'user_id': profile.userId,
      'name': profile.name,
      'quote': profile.quote,
      'avatar_path': profile.avatarStoragePath, // NEVER send local file path
      'updated_at': profile.updatedAt?.toUtc().toIso8601String(),
    };
  }

  UserProfileModel _profileFromRemoteMap(Map<String, dynamic> map) {
    final updatedAtStr = map['updated_at'] as String?;
    final updatedAt = updatedAtStr != null
        ? DateTime.parse(updatedAtStr).toLocal()
        : null;

    return UserProfileModel(
      userId: map['user_id'] as String,
      name: map['name'] as String,
      quote: map['quote'] as String? ?? '',
      avatarPath: null,
      avatarStoragePath: map['avatar_path'] as String?,
      email: null,
      isGuest: false,
      updatedAt: updatedAt,
    );
  }
}
