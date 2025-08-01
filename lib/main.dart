import 'package:flutter/material.dart';
import 'package:prayer_friend/app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⛅️ Timezone 초기화
  tz.initializeTimeZones();

  // 🔔 로컬 알림 초기화
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  const initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // 🔐 Supabase 초기화
  await Supabase.initialize(
    url: 'https://yahndexxijeezndtnnlb.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlhaG5kZXh4aWplZXpuZHRubmxiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQwMzA0NzMsImV4cCI6MjA2OTYwNjQ3M30.eHAqb3c9GCIuL7kdqOR93O_Ma5fffTlg9PMLJxoY72Y',
  );

  runApp(const PrayerFriendApp());
}
