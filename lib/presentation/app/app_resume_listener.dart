import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/services/app_resume_signal.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/app/task_details_arguments.dart';

/// Calls [onResume] each time the app returns to the foreground.
class AppResumeListener extends StatefulWidget {
  const AppResumeListener({
    super.key,
    required this.onResume,
    required this.notificationTaskIds,
    required this.child,
  });

  final VoidCallback onResume;
  final Stream<String> notificationTaskIds;
  final Widget child;

  @override
  State<AppResumeListener> createState() => _AppResumeListenerState();
}

class _AppResumeListenerState extends State<AppResumeListener> {
  late final AppLifecycleListener _listener;
  StreamSubscription<String>? _notificationSubscription;
  String? _lastTaskId;
  DateTime? _lastResponseAt;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _handleResume);
    _notificationSubscription = widget.notificationTaskIds.listen(_openTask);
  }

  void _handleResume() {
    widget.onResume();
    AppResumeSignal.notifyResumed();
  }

  void _openTask(String taskId) {
    final cleanId = taskId.trim();
    final navigator = AppNavigator.navigatorKey.currentState;
    if (cleanId.isEmpty ||
        cleanId.length > 128 ||
        !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(cleanId) ||
        navigator == null) {
      return;
    }
    final now = DateTime.now();
    if (_lastTaskId == cleanId &&
        _lastResponseAt != null &&
        now.difference(_lastResponseAt!) < const Duration(seconds: 1)) {
      return;
    }
    _lastTaskId = cleanId;
    _lastResponseAt = now;
    navigator.pushNamed(
      AppRoutes.taskDetails,
      arguments: TaskDetailsArguments(taskId: cleanId),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    _notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
