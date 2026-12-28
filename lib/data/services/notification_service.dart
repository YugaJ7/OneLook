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

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Your activities, supplements, goals and reports',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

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
        ? await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission()
        : await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
    return isGranted ?? false;
  }

  @override
  Future<void> schedule(List<PlannedReminder> reminders) async {
    if (!_isSupported) return;
    await _initialize();
    await _plugin.cancelAllPendingNotifications();
    for (final (id, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
        notificationDetails: _details,
        // Exact alarms need a permission that reminders don't justify.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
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
      notificationDetails: _details,
    );
  }
}
