import 'package:flutter/foundation.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/data/models/task_occurrence_model.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/data/models/user_profile_model.dart';

abstract interface class SyncRemoteDataSource {
  bool get isConfigured;

  UserModel? getCurrentUser();

  Future<List<TaskModel>> pushTasks(String userId, List<TaskModel> localTasks);

  Future<List<TaskModel>> fetchRemoteTasks(
    String userId,
    DateTime? lastSyncedAt,
  );

  Future<List<TaskOccurrenceModel>> pushOccurrences(
    String userId,
    List<TaskOccurrenceModel> localOccurrences,
  );

  Future<List<TaskOccurrenceModel>> fetchRemoteOccurrences(
    String userId,
    DateTime? lastSyncedAt,
  );

  Future<UserProfileModel?> pushProfile(UserProfileModel profile);

  Future<UserProfileModel?> fetchRemoteProfile(String userId);

  Future<String?> uploadAvatar(String userId, String filePath);

  Future<Uint8List?> downloadAvatar(String storagePath);

  Future<void> deleteAvatar(String storagePath);
}
