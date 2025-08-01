import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> schedulePrayerReminder({int hour = 22, int minute = 0}) async {
  final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 1));
  final targetTime = tz.TZDateTime(tz.local, scheduledDate.year, scheduledDate.month,
      scheduledDate.day, hour, minute);

  await flutterLocalNotificationsPlugin.zonedSchedule(
    0,
    '기도친구 🕊️',
    '오늘의 기도제목을 확인할 시간이에요!',
    targetTime,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_channel',
        '기도 알림',
        channelDescription: '매일 기도 알림',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
    UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}
