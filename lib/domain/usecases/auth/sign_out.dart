import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/auth_repository.dart';

final class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({bool everywhere = false}) =>
      _repository.signOut(everywhere: everywhere);
}
