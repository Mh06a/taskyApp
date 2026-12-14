import 'package:tasky/core/utils/guard.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/data/datasources/local/user_data_local_data_source.dart';
import 'package:tasky/domain/repositories/user_data_repository.dart';

final class UserDataRepositoryImpl implements UserDataRepository {
  const UserDataRepositoryImpl(this._dataSource);

  final UserDataLocalDataSource _dataSource;

  @override
  Future<Result<void>> clearAllUserData(String userId) {
    return guard<void>(() => _dataSource.clearAllUserData(userId));
  }
}
