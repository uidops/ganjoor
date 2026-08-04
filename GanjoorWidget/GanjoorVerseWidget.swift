import SwiftUI
import WidgetKit

struct GanjoorEntry: TimelineEntry, Sendable {
    let date: Date
    let verse: GanjoorVerse
}

struct GanjoorProvider: TimelineProvider {
    func placeholder(in context: Context) -> GanjoorEntry {
        GanjoorEntry(date: Date(), verse: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (GanjoorEntry) -> Void) {
        completion(GanjoorEntry(date: Date(), verse: .placeholder))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<GanjoorEntry>) -> Void) {
        Task {
            let verse = await GanjoorVerseService.shared.fetchVerse()
            let entry = GanjoorEntry(date: Date(), verse: verse)
            let nextRefresh = Calendar.current.date(byAdding: .minute, value: 1, to: entry.date) ?? entry.date.addingTimeInterval(60)
            completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
        }
    }
}

struct GanjoorVerseWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    let entry: GanjoorEntry

    var body: some View {
        ZStack {
            widgetBackgroundColor

            VStack(alignment: .trailing, spacing: spacing) {
                VStack(alignment: .trailing, spacing: 6) {
                    Text(entry.verse.firstLine)
                    Text(entry.verse.secondLine)
                }
                .environment(\.layoutDirection, .rightToLeft)
                .font(verseFont)
                .foregroundStyle(verseColor)
                .lineLimit(lineLimit)
                .minimumScaleFactor(0.72)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)

                Spacer(minLength: 2)

                Text(entry.verse.poet)
                    .font(poetFont)
                    .foregroundStyle(poetColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(padding)
        }
        .environment(\.layoutDirection, .leftToRight)
        .widgetURL(entry.verse.sourceURL)
        .containerBackground(for: .widget) {
            widgetBackgroundColor
        }
    }

    private var widgetBackgroundColor: Color {
        Color(red: 0.98, green: 0.965, blue: 0.925)
    }

    private var verseColor: Color {
        renderingMode == .fullColor ? Color(red: 0.13, green: 0.12, blue: 0.11) : .primary
    }

    private var poetColor: Color {
        renderingMode == .fullColor ? Color(red: 0.30, green: 0.45, blue: 0.39) : .secondary
    }

    private var padding: CGFloat {
        switch family {
        case .systemSmall: 14
        case .systemMedium: 18
        default: 22
        }
    }

    private var spacing: CGFloat {
        family == .systemSmall ? 8 : 12
    }

    private var lineLimit: Int {
        family == .systemSmall ? 2 : 4
    }

    private var verseFont: Font {
        switch family {
        case .systemSmall: .headline
        case .systemMedium: .title3.weight(.semibold)
        default: .title2.weight(.semibold)
        }
    }

    private var poetFont: Font {
        family == .systemSmall ? .caption : .footnote
    }
}

struct GanjoorVerseWidget: Widget {
    let kind = "GanjoorVerseWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GanjoorProvider()) { entry in
            GanjoorVerseWidgetView(entry: entry)
        }
        .configurationDisplayName("Ganjoor")
        .description("نمایش یک بیت تازه از گنجور")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .containerBackgroundRemovable(false)
    }
}

@main
struct GanjoorWidgetBundle: WidgetBundle {
    var body: some Widget {
        GanjoorVerseWidget()
    }
}
