import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart'; // 예시: 로그인 화면으로 시작

class PrayerFriendApp extends StatelessWidget {
  const PrayerFriendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '기도친구',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginScreen(), // 나중에 HomeScreen() 등으로 바꿔도 됨
    );
  }
}
