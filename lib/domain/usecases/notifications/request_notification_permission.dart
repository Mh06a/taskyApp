import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';

final class RequestNotificationPermission {
  const RequestNotificationPermission(this._repository);

  final NotificationRepository _repository;

  /// Ok(true) when notifications are allowed.
  Future<Result<bool>> call() => _repository.requestPermission();
}
