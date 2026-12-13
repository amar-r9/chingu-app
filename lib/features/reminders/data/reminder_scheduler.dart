import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_models.dart';

/// Shows reminders as notifications on this phone.
abstract class ReminderScheduler {
  /// Asks for notification permission (only when the user sets a reminder).
  Future<bool> allow();
  Future<void> schedule(Reminder reminder);
  Future<void> cancel(String reminderId);
}

/// A stable int id for a reminder (FNV-1a), so it can be cancelled later.
int notificationId(String reminderId) {
  var h = 0x811c9dc5;
  for (final c in reminderId.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7fffffff;
  }
  return h;
}

class DeviceReminderScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> allow() async {
    try {
      await _init();
      if (Platform.isIOS) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, sound: true) ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          true;
    } catch (e) {
      debugPrint('[Chingu] notifications unavailable: $e');
      return false;
    }
  }

  @override
  Future<void> schedule(Reminder r) async {
    await _init();
    final local = DateTime.tryParse(r.at);
    if (local == null) return;
    tz.Location zone;
    try {
      zone = tz.getLocation(r.timeZone ?? 'Asia/Kolkata');
    } catch (_) {
      zone = tz.local;
    }
    final when = tz.TZDateTime(
      zone,
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    );
    if (when.isBefore(tz.TZDateTime.now(zone))) return;
    await _plugin.zonedSchedule(
      id: notificationId(r.id),
      scheduledDate: when,
      title: 'Chingu',
      body: r.text,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          'Reminders',
          channelDescription: 'Reminders you asked Chingu for',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(String reminderId) async {
    await _init();
    await _plugin.cancel(id: notificationId(reminderId));
  }
}
