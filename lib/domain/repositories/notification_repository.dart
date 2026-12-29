import 'dart:async';

import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';


abstract interface class NotificationRepository {
  Stream<String> get notificationTaskIds;

  /// Asks the OS for permission to show notifications.
  /// Returns whether notifications are allowed.
  Future<Result<bool>> requestPermission();

  Future<Result<bool>> areNotificationsAllowed();

  Future<Result<void>> cancelReminder(String taskId);

  /// Makes [plans] the complete set of pending reminders: schedules each one
  /// and cancels every other pending reminder. A task may have several plans. With notifications turned off
  /// in settings, cancels everything.
  Future<Result<void>> rescheduleAllReminders(List<ReminderPlan> plans);
}
