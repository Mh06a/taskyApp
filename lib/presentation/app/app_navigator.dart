import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/app/repeat_schedule_arguments.dart';
import 'package:tasky/presentation/app/task_details_arguments.dart';

abstract final class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final Completer<void> _started = Completer<void>();

  /// Completes once the splash screen has been replaced. Opening a screen
  /// earlier would let the splash replace it.
  static Future<void> get started => _started.future;

  static void markStarted() {
    if (!_started.isCompleted) _started.complete();
  }

  static Future<void> openTaskDetails(
    BuildContext context,
    TaskInstance instance,
  ) {
    return Navigator.of(context).pushNamed(
      AppRoutes.taskDetails,
      arguments: TaskDetailsArguments(
        taskId: instance.task.id,
        date: instance.isRecurring ? instance.date : null,
      ),
    );
  }

  static Future<void> openTaskForm(BuildContext context, [Task? task]) {
    return Navigator.of(context).pushNamed(AppRoutes.taskForm, arguments: task);
  }

  /// Resolves to the chosen rule, or null when the user cancelled.
  static Future<RecurrenceRule?> openRepeatSchedule(
    BuildContext context, {
    required DateTime dueDate,
    RecurrenceRule? rule,
  }) {
    return Navigator.of(context).pushNamed<RecurrenceRule?>(
      AppRoutes.repeatSchedule,
      arguments: RepeatScheduleArguments(dueDate: dueDate, rule: rule),
    );
  }
}
