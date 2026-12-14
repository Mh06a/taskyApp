import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/constants/profile_table.dart';
import 'package:tasky/domain/entities/user_profile.dart';

final class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.userId,
    required super.name,
    super.quote,
    super.avatarPath,
    super.avatarStoragePath,
    super.email,
    super.isGuest = true,
    super.updatedAt,
  });

  factory UserProfileModel.fromEntity(UserProfile profile) {
    return UserProfileModel(
      userId: profile.userId,
      name: profile.name,
      quote: profile.quote,
      avatarPath: profile.avatarPath,
      avatarStoragePath: profile.avatarStoragePath,
      email: profile.email,
      isGuest: profile.isGuest,
      updatedAt: profile.updatedAt,
    );
  }

  factory UserProfileModel.fromMap(
    Map<String, dynamic> map, {
    String? avatarPath,
  }) {
    final rawUserId = map[ProfileTable.userId] as String?;
    if (rawUserId == null || rawUserId.trim().isEmpty) {
      throw const StorageException(
        'Database record corrupted: missing user_id in profiles.',
      );
    }

    final updatedAtMs = map[ProfileTable.updatedAt] as int?;

    return UserProfileModel(
      userId: rawUserId,
      name: map[ProfileTable.userName] as String,
      quote: map[ProfileTable.quote] as String? ?? '',
      avatarPath: avatarPath,
      avatarStoragePath: map[ProfileTable.avatarStoragePath] as String?,
      email: map[ProfileTable.email] as String?,
      isGuest: (map[ProfileTable.isGuest] as int? ?? 1) == 1,
      updatedAt: updatedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(updatedAtMs)
          : null,
    );
  }

  UserProfile toEntity() {
    return UserProfile(
      userId: userId,
      name: name,
      quote: quote,
      avatarPath: avatarPath,
      avatarStoragePath: avatarStoragePath,
      email: email,
      isGuest: isGuest,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap({String? avatarFileName}) {
    return {
      ProfileTable.userId: userId,
      ProfileTable.userName: name,
      ProfileTable.quote: quote,
      ProfileTable.avatarFile: avatarFileName,
      ProfileTable.avatarStoragePath: avatarStoragePath,
      ProfileTable.email: email,
      ProfileTable.isGuest: isGuest ? 1 : 0,
      ProfileTable.updatedAt: updatedAt?.millisecondsSinceEpoch,
    };
  }
}
