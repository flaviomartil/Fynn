import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'practice_store.dart';
import 'study_plan.dart';

/// Local notification system. Funny Hinglish, hard anti-spam rules:
/// max 2 notifications per calendar day total (Question of the Day
/// counts as one), quiet hours 23:00-07:00, one off switch in Settings.
/// Everything is scheduled on-device on app open; opening the app
/// re-arms the schedule, so nudges only fire when the user stays away.

const _enabledKey = 'fynn_notifications_enabled_v1';

Future<bool> notificationsEnabled() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_enabledKey) ?? true;
}

Future<void> setNotificationsEnabled(bool enabled) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_enabledKey, enabled);
  if (!enabled) await cancelEngagementNotifications();
}

class PlannedNotification {
  const PlannedNotification(this.id, this.when, this.title, this.body);
  final int id;
  final DateTime when;
  final String title;
  final String body;
}

// Rotating funny lines. Respectful, never harsh guilt-tripping.
const inactivityLines = <String>[
  'Bhai, placement ki taiyaari kar le — 5 sawal, bas 5 minute.',
  'Hostel ki chai thandi ho gayi, streak bhi thanda pad raha hai. Ek sawal kar le?',
  'Interviewer wait nahi karega bhai. Aaj ek chhota sa mock ho jaye?',
  'Mummy papa baithe hain, aur Fynn bhi. 2 minute de de, bas.',
  'DSA ka ek sawal aaj, kal interview me wahi kaam aayega.',
];

const streakLines = <String>[
  'Streak tootne wala hai bhai, 2 minute de de.',
  'Aaj ka din khaali ja raha hai — ek sawal aur streak safe.',
  'Streak bacha le bhai, kal subah regret hoga warna.',
];

String _pick(List<String> lines, DateTime day) =>
    lines[day.day % lines.length];

bool _inQuietHours(DateTime t) => t.hour >= 23 || t.hour < 7;

/// Pure scheduling logic — unit tested. [qodDays] are days already
/// carrying a Question-of-the-Day notification (09:00), counting
/// toward the 2/day cap.
List<PlannedNotification> planEngagementNotifications({
  required DateTime now,
  required int streak,
  required bool openedToday,
  DriveTarget? drive,
  String? weakTopicName,
  required int questionsDone,
  Set<String> qodDays = const {},
}) {
  final today = DateTime(now.year, now.month, now.day);
  DateTime at(int addDays, int hour) =>
      DateTime(today.year, today.month, today.day + addDays, hour);
  final candidates = <PlannedNotification>[];

  // Streak-at-risk: tomorrow 20:00 (today is covered — app is open now).
  // Fires only if tomorrow also passes without opening.
  if (streak > 0) {
    candidates.add(PlannedNotification(10, at(1, 20), 'Fynn — streak',
        _pick(streakLines, at(1, 20))));
  }

  // Inactivity nudges at +2/+4/+6 days, 10:00. Max 1 per 2 days,
  // stops after 3 ignored (no more are ever scheduled).
  for (var i = 0; i < 3; i++) {
    final when = at(2 + i * 2, 10);
    candidates.add(PlannedNotification(
        20 + i, when, 'Fynn', _pick(inactivityLines, when)));
  }

  // Drive countdown at 7/3/1 days before, 08:00.
  if (drive != null && drive.company != null) {
    final name = drive.company!.name;
    var id = 30;
    for (final daysBefore in [7, 3, 1]) {
      final when = DateTime(drive.date.year, drive.date.month,
          drive.date.day - daysBefore, 8);
      if (when.isAfter(now)) {
        candidates.add(PlannedNotification(id, when, 'Fynn — drive countdown',
            '$name drive $daysBefore din me hai bhai, aaj ka plan ready hai.'));
      }
      id++;
    }
  }

  // Weak-topic reminder: next Wednesday 18:00, weekly cadence via re-arm.
  if (weakTopicName != null) {
    var add = (DateTime.wednesday - today.weekday) % 7;
    if (add == 0) add = 7;
    candidates.add(PlannedNotification(40, at(add, 18), 'Fynn — weak topic',
        '$weakTopicName thoda weak hai bhai, 5 sawal kar le, pakka ho jayega.'));
  }

  // Weekly progress: next Sunday 19:00, real numbers only.
  var addSunday = (DateTime.sunday - today.weekday) % 7;
  if (addSunday == 0) addSunday = 7;
  candidates.add(PlannedNotification(50, at(addSunday, 19), 'Fynn — weekly',
      'Is hafte ka haal: $questionsDone sawal done, $streak din ki streak. Lage raho bhai.'));

  // Anti-spam: future only, no quiet hours, max 2 per calendar day
  // (QoD counts). Earlier-scheduled candidates win the slots.
  final perDay = <String, int>{
    for (final d in qodDays) d: 1,
  };
  final planned = <PlannedNotification>[];
  candidates.sort((a, b) => a.when.compareTo(b.when));
  for (final c in candidates) {
    if (!c.when.isAfter(now) || _inQuietHours(c.when)) continue;
    final key = PracticeStore.dateKey(c.when);
    if ((perDay[key] ?? 0) >= 2) continue;
    perDay[key] = (perDay[key] ?? 0) + 1;
    planned.add(c);
  }
  return planned;
}

const _engagementIds = [10, 20, 21, 22, 30, 31, 32, 40, 50];

Future<FlutterLocalNotificationsPlugin> _plugin() async {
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
  return plugin;
}

Future<void> cancelEngagementNotifications() async {
  try {
    final plugin = await _plugin();
    for (final id in _engagementIds) {
      await plugin.cancel(id: id);
    }
  } catch (_) {}
}

/// Re-arm engagement notifications from current state. Call on every
/// app open. Best-effort: never throws.
Future<void> scheduleEngagementNotifications() async {
  try {
    if (!await notificationsEnabled()) return;
    final store = PracticeStore.instance;
    final now = DateTime.now();
    final qodDays = <String>{};
    var firstQod = DateTime(now.year, now.month, now.day);
    if (!DateTime(firstQod.year, firstQod.month, firstQod.day, 9)
        .isAfter(now)) {
      firstQod = DateTime(firstQod.year, firstQod.month, firstQod.day + 1);
    }
    for (var i = 0; i < 7; i++) {
      qodDays.add(PracticeStore.dateKey(
          DateTime(firstQod.year, firstQod.month, firstQod.day + i)));
    }
    final weak = weakTopics(store, limit: 1);
    final planned = planEngagementNotifications(
      now: now,
      streak: store.currentStreak,
      openedToday: store.openedOn(now),
      drive: await DriveTargetStore.load(),
      weakTopicName: weak.isEmpty ? null : weak.first.name,
      questionsDone: store.done.length,
      qodDays: qodDays,
    );
    final plugin = await _plugin();
    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    for (final id in _engagementIds) {
      await plugin.cancel(id: id);
    }
    for (final n in planned) {
      await plugin.zonedSchedule(
        id: n.id,
        title: n.title,
        body: n.body,
        scheduledDate:
            tz.TZDateTime(tz.local, n.when.year, n.when.month, n.when.day, n.when.hour),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'fynn_reminders',
            'Placement reminders',
            channelDescription:
                'Gentle nudges to keep your placement prep going.',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  } catch (_) {
    // Best-effort; notifications must never break app start.
  }
}

/// Ask Android 13+ POST_NOTIFICATIONS permission. Returns granted state
/// (true on older Android / when already granted). Never throws.
Future<bool> requestNotificationPermission() async {
  try {
    final plugin = await _plugin();
    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final granted = await android.requestNotificationsPermission();
    return granted ?? true;
  } catch (_) {
    return false;
  }
}

/// Immediate test notification so the user can verify delivery on
/// device (Settings button). Returns false if permission is missing.
Future<bool> sendTestNotification() async {
  try {
    if (!await requestNotificationPermission()) return false;
    final plugin = await _plugin();
    await plugin.show(
      id: 99,
      title: 'Fynn — test',
      body: 'Notification chal raha hai bhai. Subah 9 baje Question of the Day aayega.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'fynn_daily',
          'Daily question',
          channelDescription: 'One interview question every morning at 09:00.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
    return true;
  } catch (_) {
    return false;
  }
}
