import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';

final class GetNotificationPermission {
  const GetNotificationPermission(this._repository);

  final NotificationRepository _repository;

  Future<Result<bool>> call() => _repository.areNotificationsAllowed();
}
