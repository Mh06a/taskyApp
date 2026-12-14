import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/user_profile.dart';
import 'package:tasky/domain/repositories/profile_repository.dart';
import 'package:tasky/domain/usecases/profile/delete_avatar_usecase.dart';

final class SaveProfile {
  const SaveProfile(
    this._repository,
    this._deleteAvatar, {
    Clock clock = DateTime.now,
  }) : _clock = clock;

  final ProfileRepository _repository;
  final DeleteAvatarUseCase _deleteAvatar;
  final Clock _clock;

  Future<Result<UserProfile>> call(UserProfile profile) async {
    var cleaned = profile.copyWith(
      name: profile.name.trim(),
      quote: profile.quote.trim(),
      updatedAt: _clock(),
    );

    final error =
        Validators.userName(cleaned.name) ?? Validators.quote(cleaned.quote);

    if (error != null) {
      return Err<UserProfile>(ValidationFailure(error));
    }

    final currentResult = await _repository.getProfile(cleaned.userId);
    if (currentResult.isErr) {
      return Err<UserProfile>(currentResult.failureOrNull!);
    }

    final previousProfile = currentResult.valueOrNull;
    final previousAvatarPath = previousProfile?.avatarPath;
    final newAvatarPath = cleaned.avatarPath;

    // The avatar was removed: forget its cloud copy too, so the next sync
    // does not bring the old picture back.
    if (newAvatarPath == null && previousAvatarPath != null) {
      cleaned = cleaned.copyWith(avatarStoragePath: null);
    }

    final saveResult = await _repository.saveProfile(cleaned);
    if (saveResult.isErr) {
      return Err<UserProfile>(saveResult.failureOrNull!);
    }

    if (previousAvatarPath != null && previousAvatarPath != newAvatarPath) {
      await _deleteAvatar(previousAvatarPath);
    }

    return Ok<UserProfile>(cleaned);
  }
}
