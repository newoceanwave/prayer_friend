import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), prayer: "기도제목 로딩 중...")
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        completion(SimpleEntry(date: Date(), prayer: loadPrayer()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let entry = SimpleEntry(date: Date(), prayer: loadPrayer())
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
        completion(timeline)
    }

    func loadPrayer() -> String {
        let defaults = UserDefaults(suiteName: "group.prayerfriend.widget")
        return defaults?.string(forKey: "last_prayer") ?? "오늘의 기도제목 없음"
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let prayer: String
}

struct PrayerFriendWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        Text(entry.prayer)
            .font(.headline)
            .padding()
    }
}

@main
struct PrayerFriendWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PrayerFriendWidget", provider: Provider()) { entry in
            PrayerFriendWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("기도친구 위젯")
        .description("오늘의 기도제목을 표시합니다.")
    }
}
