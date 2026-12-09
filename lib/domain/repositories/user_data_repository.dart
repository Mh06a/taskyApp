import 'package:tasky/core/utils/result.dart';

abstract interface class UserDataRepository {
  /// Atomically clears all local user-owned data (tasks, occurrences, profile) for [userId].
  Future<Result<void>> clearAllUserData(String userId);
}
