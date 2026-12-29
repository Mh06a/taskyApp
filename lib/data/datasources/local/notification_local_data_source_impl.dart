import 'dart:async';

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

  /// Not broadcast on purpose: it keeps a tap that arrives before the app
  /// starts listening.
  final StreamController<String> _taskIds = StreamController<String>();
  bool _initialized = false;
  bool _launchDetailsRead = false;
  Future<void>? _initialization;
  Future<void> _replacementQueue = Future<void>.value();

  static const int _maxPending = 60;

  @override
  Stream<String> get notificationTaskIds => _taskIds.stream;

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

  Future<void> _ensureInitialized() {
    if (_initialized) return Future<void>.value();
    return _initialization ??= _initialize().whenComplete(() {
      _initialization = null;
    });
  }

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    final localTimezone = await const MethodChannel('tasky/device_timezone')
        .invokeMethod<String>('getLocalTimezone');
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
    final success = await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) =>
          _emitTaskId(response.payload),
    );
    if (success == false) {
      throw StateError('Local notification plugin initialization failed.');
    }
    _initialized = true;
    if (!_launchDetailsRead) {
      _launchDetailsRead = true;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        _emitTaskId(launch?.notificationResponse?.payload);
      }
    }
  }

  void _emitTaskId(String? payload) {
    final taskId = taskIdFromPayload(payload);
    if (taskId == null) return;
    if (!_taskIds.isClosed) _taskIds.add(taskId);
  }

  static String? taskIdFromPayload(String? payload) {
    final value = payload?.trim();
    if (value == null ||
        value.isEmpty ||
        value.length > 128 ||
        !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(value)) {
      return null;
    }
    return value;
  }

  Future<bool> _enabledInSettings() async {
    final settings = _settings;
    if (settings == null) return true;
    return (await settings.getSettings()).notificationsEnabled;
  }

  /// Stable 31-bit id for one reminder of a task, FNV-1a. The same on every
  /// run and platform. [slot] numbers the upcoming reminders of one task.
  static int notificationIdFor(String taskId, [int slot = 0]) {
    final key = slot == 0 ? taskId : '$taskId#$slot';
    var hash = 0x811c9dc5;
    for (var i = 0; i < key.length; i++) {
      hash ^= key.codeUnitAt(i);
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

    return false;
  }

  @override
  Future<bool> areNotificationsAllowed() async {
    await _ensureInitialized();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) return (await ios.checkPermissions())?.isEnabled ?? false;

    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      return (await macos.checkPermissions())?.isEnabled ?? false;
    }

    return false;
  }

  Future<void> _schedule(int id, Task task, DateTime at) async {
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
        // Lets every reminder of a task be found again when cancelling.
        payload: task.id,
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

    final pending = await _plugin.pendingNotificationRequests();
    final ids = <int>{
      notificationIdFor(taskId),
      for (final request in pending)
        if (request.payload == taskId) request.id,
    };
    for (final id in ids) {
      await _plugin.cancel(id);
    }
  }

  @override
  Future<void> replaceAllReminders(List<ReminderPlan> plans) {
    final replacement = _replacementQueue.then(
      (_) => _replaceAllReminders(plans),
    );
    _replacementQueue = replacement.catchError((Object _) {});
    return replacement;
  }

  Future<void> _replaceAllReminders(List<ReminderPlan> plans) async {
    await _ensureInitialized();

    if (!await _enabledInSettings() || !await areNotificationsAllowed()) {
      await _plugin.cancelAll();
      return;
    }

    final now = DateTime.now();
    final upcoming = plans.where((plan) => plan.at.isAfter(now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final slots = <String, int>{};
    final wanted = <int, ReminderPlan>{};
    for (final plan in upcoming.take(_maxPending)) {
      final slot = slots.update(plan.task.id, (n) => n + 1, ifAbsent: () => 0);
      wanted[notificationIdFor(plan.task.id, slot)] = plan;
    }

    // Remove prior dates first so an edit can never leave its stale alarm
    // active if a replacement request fails. Only pending ones: cancelAll()
    // would also clear reminders the user has not read yet.
    for (final request in await _plugin.pendingNotificationRequests()) {
      await _plugin.cancel(request.id);
    }

    Object? firstError;
    for (final MapEntry(key: id, value: plan) in wanted.entries) {
      try {
        await _schedule(id, plan.task, plan.at);
      } catch (error) {
        firstError ??= error;
      }
    }
    if (firstError != null) {
      throw StateError('Some reminders could not be scheduled: $firstError');
    }
  }
}
