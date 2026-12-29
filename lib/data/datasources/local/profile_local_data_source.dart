import 'package:tasky/data/models/user_profile_model.dart';

abstract interface class ProfileLocalDataSource {
  Future<UserProfileModel?> getProfile(String userId);

  Future<void> saveProfile(UserProfileModel profile);

  Future<void> clearProfile(String userId);
}
