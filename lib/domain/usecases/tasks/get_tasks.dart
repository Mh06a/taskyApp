import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class GetTasks {
  const GetTasks(this._repository);

  final TasksRepository _repository;

  Future<Result<List<Task>>> call(String userId) {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Future.value(
        Err<List<Task>>(const ValidationFailure(ValidationError.invalidUserId)),
      );
    }
    return _repository.getTasks(cleanUserId);
  }

  Stream<Result<List<Task>>> watch(String userId) {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Stream.value(
        Err<List<Task>>(const ValidationFailure(ValidationError.invalidUserId)),
      );
    }
    return _repository.watchTasks(cleanUserId);
  }
}
