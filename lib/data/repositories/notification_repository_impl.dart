import 'dart:async';

import 'package:tasky/core/utils/guard.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/data/datasources/local/notification_local_data_source.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';

import 'package:tasky/domain/repositories/notification_repository.dart';

final class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._dataSource);

  final NotificationLocalDataSource _dataSource;

  @override
  Stream<String> get notificationTaskIds => _dataSource.notificationTaskIds;

  @override
  Future<Result<bool>> requestPermission() {
    return guard<bool>(_dataSource.requestPermission);
  }

  @override
  Future<Result<bool>> areNotificationsAllowed() {
    return guard<bool>(_dataSource.areNotificationsAllowed);
  }

  @override
  Future<Result<void>> cancelReminder(String taskId) {
    return guard<void>(() => _dataSource.cancelReminder(taskId));
  }

  @override
  Future<Result<void>> rescheduleAllReminders(List<ReminderPlan> plans) {
    return guard<void>(() => _dataSource.replaceAllReminders(plans));
  }
}
