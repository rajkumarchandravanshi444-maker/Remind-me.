import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'task.dart';

final _plugin = FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  tzdata.initializeTimeZones();
  await _plugin.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  ));
  await _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
}

Future<void> _schedule(int id, String title, String body, DateTime at) async {
  if (!at.isAfter(DateTime.now())) return;
  await _plugin.zonedSchedule(
    id,
    title,
    body,
    tz.TZDateTime.from(at, tz.UTC),
    const NotificationDetails(
      android: AndroidNotificationDetails('reminders', 'Reminders',
          importance: Importance.max, priority: Priority.high),
      iOS: DarwinNotificationDetails(),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );
}

/// Sab reminders dobara set karta hai.
Future<void> reschedule(List<Task> tasks) async {
  await _plugin.cancelAll();
  final open = tasks.where((t) => !t.done).toList()
    ..sort((a, b) => a.due.compareTo(b.due));
  // iPhone sirf 64 pending notifications rakhta hai.
  for (final t in open.where((t) => t.due.isAfter(DateTime.now())).take(50)) {
    await _schedule(t.id, 'Yaad hai na?', t.title, t.due);
  }
  // Agle 7 din, subah 8 baje ki summary.
  final now = DateTime.now();
  for (var i = 0; i < 7; i++) {
    final at = DateTime(now.year, now.month, now.day + i, 8);
    final end = DateTime(at.year, at.month, at.day + 1);
    final start = DateTime(at.year, at.month, at.day);
    final today = open.where((t) => !t.due.isBefore(start) && t.due.isBefore(end)).length;
    final pending = open.where((t) => t.due.isBefore(start)).length;
    if (today + pending == 0) continue;
    await _schedule(i + 1, 'Good morning', 'Aaj ke kaam: $today, pending: $pending', at);
  }
}
