import SwiftUI
import WidgetKit
import WidgetShared

struct HelloEntry: TimelineEntry {
    let date: Date
}

struct HelloProvider: TimelineProvider {
    func placeholder(in context: Context) -> HelloEntry { .init(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (HelloEntry) -> Void) {
        completion(.init(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HelloEntry>) -> Void) {
        let entry = HelloEntry(date: .now)
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(15 * 60))))
    }
}

struct HelloView: View {
    let entry: HelloEntry

    var body: some View {
        VStack {
            Text("hello").font(.headline)
            Text(entry.date, style: .time)
        }
        .containerBackground(WidgetTheme.background, for: .widget)
    }
}

struct HelloWidget: Widget {
    let kind = "HelloWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HelloProvider()) { entry in
            HelloView(entry: entry)
        }
        .configurationDisplayName("Hello")
        .description("Hello widget showing the time")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    HelloWidget()
} timeline: {
    HelloEntry(date: .now)
}
