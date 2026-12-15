import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum ReminderResult {
  ok,
  denied, // the user said no to notifications
  unavailable, // this device or browser cannot show them
}

/// The one device feature of KhanaPlan: the weekly local notification (FR-08).
/// Nothing here throws: every problem comes back as a [ReminderResult], so a
/// denied permission can never crash the app.
class ReminderService {
  static const _weeklyId = 1;
  static const _testId = 2;
  static const _payload = 'make-plan';
  static const _title = 'Time to plan next week';
  static const _body = 'Tap to build 7 days of meals inside your budget.';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'weekly_reminder',
      'Weekly planning reminder',
      channelDescription: 'Reminds you to plan next week\'s meals',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Timer? _webTimer;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  WebFlutterLocalNotificationsPlugin? get _web =>
      _plugin.resolvePlatformSpecificImplementation<WebFlutterLocalNotificationsPlugin>();

  /// [onTap] runs when the user taps a notification, also when that tap
  /// started the app.
  Future<void> init({required VoidCallback onTap}) async {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) return;
    try {
      tz_data.initializeTimeZones();
      await _setLocalZone();
      final started = await _plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('ic_notification')),
        onDidReceiveNotificationResponse: (response) {
          if (response.payload == _payload) onTap();
        },
      );
      _ready = started ?? false;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch != null && launch.didNotificationLaunchApp && launch.notificationResponse?.payload == _payload) {
        onTap();
      }
    } catch (e) {
      debugPrint('Notifications are not available: $e');
    }
  }

  Future<void> _setLocalZone() async {
    if (kIsWeb) return; // the browser timer uses normal local time
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
    }
  }

  /// Shows the system permission question (Android 13+ and browsers).
  Future<ReminderResult> askPermission() => _guard(() async {
        final allowed =
            kIsWeb ? await _web?.requestNotificationsPermission() : await _android?.requestNotificationsPermission();
        return allowed ?? false ? ReminderResult.ok : ReminderResult.denied;
      });

  /// Checks without asking.
  Future<ReminderResult> checkPermission() => _guard(() async {
        final allowed = kIsWeb
            ? _web?.permissionStatus == WebNotificationPermission.granted
            : await _android?.areNotificationsEnabled() ?? false;
        return allowed ? ReminderResult.ok : ReminderResult.denied;
      });

  /// Repeats every week on [weekday] (1 = Monday) at [hour]:[minute].
  /// Uses an inexact alarm, so Android needs no extra "exact alarm" permission.
  Future<ReminderResult> scheduleWeekly({required int weekday, required int hour, required int minute}) =>
      _guard(() async {
        final next = nextReminder(DateTime.now(), weekday: weekday, hour: hour, minute: minute);
        if (kIsWeb) {
          // Browsers cannot schedule, so the reminder works while the app is open.
          _webTimer?.cancel();
          _webTimer = Timer(next.difference(DateTime.now()), () async {
            await _show(_weeklyId);
            await scheduleWeekly(weekday: weekday, hour: hour, minute: minute);
          });
          return ReminderResult.ok;
        }
        await _plugin.zonedSchedule(
          id: _weeklyId,
          title: _title,
          body: _body,
          payload: _payload,
          scheduledDate: tz.TZDateTime(tz.local, next.year, next.month, next.day, hour, minute),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
        return ReminderResult.ok;
      });

  Future<void> cancelWeekly() async {
    _webTimer?.cancel();
    if (kIsWeb) return;
    await _guard(() async {
      await _plugin.cancel(id: _weeklyId);
      return ReminderResult.ok;
    });
  }

  /// Shows the same notification right now.
  Future<ReminderResult> showTest() => _guard(() => _show(_testId));

  Future<ReminderResult> _show(int id) => _guard(() async {
        await _plugin.show(id: id, title: _title, body: _body, payload: _payload, notificationDetails: _details);
        return ReminderResult.ok;
      });

  /// Number of reminders waiting on the phone (used by the Android test).
  Future<int> pendingCount() async => (await _plugin.pendingNotificationRequests()).length;

  Future<ReminderResult> _guard(Future<ReminderResult> Function() action) async {
    if (!_ready) return ReminderResult.unavailable;
    try {
      return await action();
    } catch (e) {
      debugPrint('Notification problem: $e');
      return ReminderResult.unavailable;
    }
  }
}

/// The first [weekday] at [hour]:[minute] after [now].
DateTime nextReminder(DateTime now, {required int weekday, required int hour, required int minute}) {
  final days = (weekday - now.weekday) % 7;
  final next = DateTime(now.year, now.month, now.day + days, hour, minute);
  return next.isAfter(now) ? next : DateTime(now.year, now.month, now.day + days + 7, hour, minute);
}
