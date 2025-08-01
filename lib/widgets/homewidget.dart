import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  // 위젯에 데이터 저장
  static Future<void> savePrayerToWidget(String content) async {
    await HomeWidget.saveWidgetData<String>('last_prayer', content);
    await HomeWidget.updateWidget(
      name: 'PrayerFriendWidget', // iOS의 widgetExtension 이름과 맞추기
      iOSName: 'PrayerFriendWidget',
    );
  }

  // 위젯에서 데이터 불러오기
  static Future<String?> loadPrayerFromWidget() async {
    return await HomeWidget.getWidgetData<String>('last_prayer');
  }

  // Flutter 앱에서 직접 위젯 업데이트
  static Future<void> refreshWidget() async {
    await HomeWidget.updateWidget(
      name: 'PrayerFriendWidget',
      iOSName: 'PrayerFriendWidget',
    );
  }
}
