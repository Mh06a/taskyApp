import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tasky/data/datasources/local/notification_local_data_source.dart';
import 'package:tasky/data/datasources/local/settings_local_data_source.dart';
import 'package:tasky/domain/entities/reminder_plan.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final class NotificationLocalDataSourceImpl
    implements NotificationLocalDataSource {
  NotificationLocalDataSourceImpl({
    SettingsLocalDataSource? settings,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _settings = settings,
       _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final SettingsLocalDataSource? _settings;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'tasky_reminders',
      'Task Reminders',
      channelDescription: 'Notifications for task reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
  );

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    final localTimezone = await const MethodChannel(
      'tasky/device_timezone',
    ).invokeMethod<String>('getLocalTimezone');
    if (localTimezone == null || localTimezone.isEmpty) {
      throw StateError('The device did not provide its local timezone.');
    }
    tz.setLocalLocation(tz.getLocation(localTimezone));

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    // A failure here is reported to the caller instead of being swallowed, so
    // the app does not believe a reminder exists when it does not.
    final success = await _plugin.initialize(initSettings);
    if (success == false) {
      throw StateError('Local notification plugin initialization failed.');
    }
    _initialized = true;
  }

  Future<bool> _enabledInSettings() async {
    final settings = _settings;
    if (settings == null) return true;
    return (await settings.getSettings()).notificationsEnabled;
  }

  /// Stable 31-bit id for a task, FNV-1a. The same on every run and platform.
  static int notificationIdFor(String taskId) {
    var hash = 0x811c9dc5;
    for (var i = 0; i < taskId.length; i++) {
      hash ^= taskId.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      return await macos.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return true;
  }

  @override
  Future<void> scheduleReminder(Task task, DateTime at) async {
    if (!await _enabledInSettings()) {
      await cancelReminder(task.id);
      return;
    }
    if (!at.isAfter(DateTime.now())) {
      await cancelReminder(task.id);
      return;
    }

    await _ensureInitialized();
    await _schedule(task, at);
  }

  Future<void> _schedule(Task task, DateTime at) async {
    final id = notificationIdFor(task.id);
    final title = task.title;
    final body = task.description.isNotEmpty ? task.description : null;
    final when = tz.TZDateTime.from(at, tz.local);

    Future<void> schedule(AndroidScheduleMode mode) {
      return _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        _details,
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (e) {
      // Exact alarms can be denied by the user on Android 12+. An approximate
      // reminder is better than none.
      if (e.code != 'exact_alarms_not_permitted') rethrow;
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  @override
  Future<void> cancelReminder(String taskId) async {
    await _ensureInitialized();
    await _plugin.cancel(notificationIdFor(taskId));
  }

  @override
  Future<void> replaceAllReminders(List<ReminderPlan> plans) async {
    await _ensureInitialized();

    if (!await _enabledInSettings()) {
      await _plugin.cancelAll();
      return;
    }

    final now = DateTime.now();
    final wanted = <int, ReminderPlan>{
      for (final plan in plans)
        if (plan.at.isAfter(now)) notificationIdFor(plan.task.id): plan,
    };

    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (!wanted.containsKey(request.id)) {
        await _plugin.cancel(request.id);
      }
    }

    for (final plan in wanted.values) {
      await _schedule(plan.task, plan.at);
    }
  }
}
