import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'app.dart';
import 'state/practice_store.dart';
import 'state/question_of_day.dart';

// Reminder messages. Rishabh adds more here over time — one is picked per reminder.
const kReminderMessages = [
  'bhai placement ki teyari kr le mummy papa baithe h',
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PracticeStore.instance.load();
  await PracticeStore.instance.recordAppOpen();
  await _setupReminders();
  await _setupQuestionOfDay();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF050505),
    systemNavigationBarColor: Color(0xFF050505),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const PlacementPrepApp());
}

/// Schedules a single reminder for 2 days from now at 10:00 local time.
/// Re-scheduled on every launch, so it only ever fires after 2 days of no opens.
Future<void> _setupReminders() async {
  try {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {}
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await plugin.cancel(id: 0);
    final day = DateTime.now().add(const Duration(days: 2));
    final when = tz.TZDateTime(tz.local, day.year, day.month, day.day, 10);
    final message = kReminderMessages[DateTime.now().day % kReminderMessages.length];
    await plugin.zonedSchedule(
      id: 0,
      title: 'Fynn',
      body: message,
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'fynn_reminders',
          'Placement reminders',
          channelDescription: 'Gentle nudges to keep your placement prep going.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  } catch (_) {
    // Reminders are best-effort; a failure here must never break app start.
  }
}

/// Daily 09:00 notification carrying today's question. Re-scheduled on every
/// launch, so the question always matches the current day.
Future<void> _setupQuestionOfDay() async {
  try {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {}
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await plugin.cancel(id: 1);
    final now = DateTime.now();
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
    if (!next.isAfter(DateTime.now())) next = next.add(const Duration(days: 1));
    await plugin.zonedSchedule(
      id: 1,
      title: 'Fynn — Question of the day',
      body: notificationBody(questionOfTheDay()),
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'fynn_daily',
          'Daily question',
          channelDescription: 'One interview question every morning at 09:00.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  } catch (_) {
    // Best-effort, like reminders; a failure must never break app start.
  }
}
