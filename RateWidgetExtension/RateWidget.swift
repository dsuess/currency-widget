import SwiftUI
import WidgetKit

struct RateWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: RateEntry

    var body: some View {
        switch family {
        case .systemMedium:
            MediumRateWidgetView(entry: entry)
        default:
            SmallRateWidgetView(entry: entry)
        }
    }
}

struct RateWidget: Widget {
    let kind: String = "RateWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: RateConfigurationIntent.self, provider: RateTimelineProvider()) { entry in
            RateWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Exchange Rates")
        .description("Live currency exchange rates from ECB.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct RateWidgetBundle: WidgetBundle {
    var body: some Widget {
        RateWidget()
    }
}
