import 'dart:async';

import 'package:tasky/domain/entities/reminder_plan.dart';


abstract interface class NotificationLocalDataSource {
  Stream<String> get notificationTaskIds;

  /// Asks the OS for permission. Returns whether notifications are allowed.
  Future<bool> requestPermission();

  /// Reads the current operating system notification permission.
  Future<bool> areNotificationsAllowed();

  Future<void> cancelReminder(String taskId);

  /// Makes [plans] the complete set of pending notifications.
  Future<void> replaceAllReminders(List<ReminderPlan> plans);
}
