import 'package:home_widget/home_widget.dart';

Future<void> updatePrayerWidget(String content) async {
  await HomeWidget.saveWidgetData<String>('today_prayer', content);
  await HomeWidget.updateWidget(
    name: 'PrayerWidget',
    iOSName: 'PrayerWidget',
  );
}
