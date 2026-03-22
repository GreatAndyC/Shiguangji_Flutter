import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
/// Notification manager service for the entire app
class NotificationManager {
  static final NotificationManager shared = NotificationManager();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  NotificationManager();

  /// Initialize notification settings
  Future<void> initialize() async {
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Request notification permission
  Future<bool> requestPermission() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    bool? granted;

    if (androidPlugin != null) {
      granted = await androidPlugin.requestNotificationsPermission();
    }

    if (iosPlugin != null) {
      granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    return granted ?? false;
  }

  /// Send an immediate local notification
  Future<void> sendNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Default Channel',
      channelDescription: 'Default notification channel',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Schedule a daily meal reminder
  Future<void> scheduleMealReminder({
    required String type,
    required int hour,
    required int minute,
    required bool enabled,
  }) async {
    final id = 'meal_reminder_$type';

    if (!enabled) {
      await cancelNotification(id);
      debugPrint('Cancelled reminder: $id');
      return;
    }

    String body;
    switch (type) {
      case 'breakfast':
        body = '新的一天开始了，记得吃早餐哦！';
        break;
      case 'lunch':
        body = '午餐时间到了，记录一下吃了什么吧！';
        break;
      case 'dinner':
        body = '晚餐时间，保持健康饮食！';
        break;
      default:
        body = '是时候记录饮食了！';
    }

    await _scheduleDailyNotification(
      id: id,
      title: '用餐提醒',
      body: body,
      hour: hour,
      minute: minute,
    );
  }

  /// Schedule water reminders (every 2 hours from 9:00 to 21:00)
  Future<void> scheduleWaterReminder({required bool enabled}) async {
    const identifierPrefix = 'water_reminder_';

    if (!enabled) {
      for (int hour = 9; hour <= 21; hour += 2) {
        await cancelNotification('$identifierPrefix$hour');
      }
      debugPrint('Cancelled water reminders');
      return;
    }

    for (int hour = 9; hour <= 21; hour += 2) {
      await _scheduleDailyNotification(
        id: '$identifierPrefix$hour',
        title: '喝水提醒',
        body: '补充水分时间到了！',
        hour: hour,
        minute: 0,
      );
    }
  }

  Future<void> _scheduleDailyNotification({
    required String id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'reminder_channel',
      'Reminder Channel',
      channelDescription: 'Reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Convert id to integer for notification
    final notificationId = id.hashCode;

    await _notifications.zonedSchedule(
      notificationId,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: id,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancelNotification(String id) async {
    final notificationId = id.hashCode;
    await _notifications.cancel(notificationId);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
