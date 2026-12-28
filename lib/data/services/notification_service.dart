import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:onelook/data/models/planned_reminder.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Notifications shown by this phone; nothing goes through a server.
abstract interface class NotificationService {
  /// Asks for permission if the user hasn't decided yet.
  Future<bool> requestPermission();

  /// Whether reminders can come at the minute, not just around it.
  Future<bool> canBeOnTime();

  /// Lets the user allow that, in the phone's settings.
  Future<void> requestOnTime();

  /// Replaces everything that was scheduled before.
  Future<void> schedule(List<PlannedReminder> reminders);

  Future<void> show(String title, String body);

  /// Removes scheduled reminders and those already in the notification shade.
  Future<void> cancelAll();
}

class DeviceNotificationService implements NotificationService {
  DeviceNotificationService({this.onTap});

  final VoidCallback? onTap;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  static NotificationDetails _detailsOf(ReminderCategory category) {
    final (id, name, description) = switch (category) {
      ReminderCategory.medication => (
          'medication',
          'Supplements and medication',
          'When a dose is due or was missed'
        ),
      ReminderCategory.hydration => (
          'hydration',
          'Hydration',
          'When it is time to drink'
        ),
      ReminderCategory.fitness => (
          'fitness',
          'Activities',
          'When an activity is planned or unfinished'
        ),
      ReminderCategory.general => (
          'reminders',
          'Goals and reports',
          'Your tasks, goals and reports'
        ),
    };
    return NotificationDetails(
      android: AndroidNotificationDetails(
        id,
        name,
        channelDescription: description,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(threadIdentifier: id),
    );
  }

  // Scheduled reminders count up from 0.
  static const _immediateId = 100000;

  static bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _initialize() => _ready ??= _setUp();

  Future<void> _setUp() async {
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      // Reminders are converted from local time, so they stay correct in UTC.
      log('Unknown time zone: $e');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => onTap?.call(),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (!_isSupported) return false;
    await _initialize();
    final isGranted = defaultTargetPlatform == TargetPlatform.android
        ? await _android?.requestNotificationsPermission()
        : await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
    return isGranted ?? false;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> canBeOnTime() async {
    if (!_isSupported) return false;
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    await _initialize();
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> requestOnTime() async {
    if (!_isSupported) return;
    await _initialize();
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> schedule(List<PlannedReminder> reminders) async {
    if (!_isSupported) return;
    await _initialize();
    await _plugin.cancelAllPendingNotifications();
    final mode = await canBeOnTime()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (final (id, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
        notificationDetails: _detailsOf(reminder.category),
        androidScheduleMode: mode,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_isSupported) return;
    await _initialize();
    await _plugin.cancelAll();
  }

  @override
  Future<void> show(String title, String body) async {
    if (!_isSupported) return;
    await _initialize();
    await _plugin.show(
      id: _immediateId + DateTime.now().millisecondsSinceEpoch % 100000,
      title: title,
      body: body,
      notificationDetails: _detailsOf(ReminderCategory.general),
    );
  }
}
