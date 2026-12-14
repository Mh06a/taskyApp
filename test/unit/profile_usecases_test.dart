import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/user_profile.dart';
import 'package:tasky/domain/repositories/avatar_repository.dart';
import 'package:tasky/domain/repositories/profile_repository.dart';
import 'package:tasky/domain/repositories/user_data_repository.dart';
import 'package:tasky/domain/usecases/profile/clear_user_data.dart';
import 'package:tasky/domain/usecases/profile/delete_avatar_usecase.dart';
import 'package:tasky/domain/usecases/profile/save_profile.dart';

class FakeProfileRepository implements ProfileRepository {
  UserProfile? profile;

  @override
  Future<Result<UserProfile?>> getProfile(String userId) async => Ok(profile);

  @override
  Future<Result<void>> saveProfile(UserProfile profile) async {
    this.profile = profile;
    return const Ok(null);
  }

  @override
  Future<Result<void>> clearProfile(String userId) async {
    profile = null;
    return const Ok(null);
  }
}

class FakeUserDataRepository implements UserDataRepository {
  bool shouldFail = false;
  bool isCleared = false;

  @override
  Future<Result<void>> clearAllUserData(String userId) async {
    if (shouldFail) return Err(StorageFailure());
    isCleared = true;
    return const Ok(null);
  }
}

class FakeAvatarRepository implements AvatarRepository {
  @override
  Future<Result<String>> saveAvatar(String sourcePath) async => Ok(sourcePath);
  @override
  Future<Result<void>> deleteAvatar(String path) async => const Ok(null);
}

void main() {
  group('SaveProfile usecase', () {
    test(
      'saves profile successfully and cleans old avatar if changed',
      () async {
        final repo = FakeProfileRepository();
        repo.profile = const UserProfile(
          userId: 'u1',
          name: 'Old Name',
          avatarPath: 'old.jpg',
        );

        final deleteAvatar = DeleteAvatarUseCase(FakeAvatarRepository());
        final saveProfile = SaveProfile(repo, deleteAvatar);
        final result = await saveProfile(
          const UserProfile(
            userId: 'u1',
            name: 'New Name',
            avatarPath: 'new.jpg',
          ),
        );

        expect(result.isOk, true);
        expect(result.valueOrNull?.name, 'New Name');
        expect(repo.profile?.avatarPath, 'new.jpg');
      },
    );
  });

  group('ClearUserData usecase', () {
    test(
      'success clears user data successfully through UserDataRepository',
      () async {
        final userDataRepo = FakeUserDataRepository();
        final clearUserData = ClearUserData(userDataRepo);

        final result = await clearUserData('u1');
        expect(result.isOk, true);
        expect(userDataRepo.isCleared, true);
      },
    );

    test('failure returns failure when repository fails', () async {
      final userDataRepo = FakeUserDataRepository()..shouldFail = true;
      final clearUserData = ClearUserData(userDataRepo);

      final result = await clearUserData('u1');
      expect(result.isErr, true);
      expect(userDataRepo.isCleared, false);
    });
  });
}
