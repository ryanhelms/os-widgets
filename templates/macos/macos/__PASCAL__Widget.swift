import SwiftUI
import WidgetKit
import WidgetShared

struct __PASCAL__Entry: TimelineEntry {
    let date: Date
}

struct __PASCAL__Provider: TimelineProvider {
    func placeholder(in context: Context) -> __PASCAL__Entry { .init(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (__PASCAL__Entry) -> Void) {
        completion(.init(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<__PASCAL__Entry>) -> Void) {
        let entry = __PASCAL__Entry(date: .now)
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(15 * 60))))
    }
}

struct __PASCAL__View: View {
    let entry: __PASCAL__Entry

    var body: some View {
        VStack {
            Text("__NAME__").font(.headline)
            Text(entry.date, style: .time)
        }
        .containerBackground(WidgetTheme.background, for: .widget)
    }
}

struct __PASCAL__Widget: Widget {
    let kind = "__PASCAL__Widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: __PASCAL__Provider()) { entry in
            __PASCAL__View(entry: entry)
        }
        .configurationDisplayName("__PASCAL__")
        .description("__DESC__")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    __PASCAL__Widget()
} timeline: {
    __PASCAL__Entry(date: .now)
}
