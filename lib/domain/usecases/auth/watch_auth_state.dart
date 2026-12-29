import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/user.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<Result<User?>> call() => _repository.watchAuthState();
}
