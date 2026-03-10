import AppIntents
import WidgetKit

struct RateTimelineProvider: AppIntentTimelineProvider {
    typealias Entry = RateEntry
    typealias Intent = RateConfigurationIntent

    func placeholder(in context: Context) -> RateEntry {
        .placeholder
    }

    func snapshot(for configuration: RateConfigurationIntent, in context: Context) async -> RateEntry {
        if context.isPreview {
            return .placeholder
        }
        return await fetchEntry(for: configuration)
    }

    func timeline(for configuration: RateConfigurationIntent, in context: Context) async -> Timeline<RateEntry> {
        let entry = await fetchEntry(for: configuration)
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: entry.date)!
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }

    private func fetchEntry(for configuration: RateConfigurationIntent) async -> RateEntry {
        let base = configuration.resolvedBase
        let target = configuration.resolvedTarget

        do {
            let (currentRate, history) = try await ExchangeRateService.fetchTrailingYearSeries(
                base: base,
                symbol: target
            )
            RateCache.saveTimeSeries(history, base: base, target: target)
            RateCache.saveCurrentRate(currentRate, base: base, target: target)
            return RateEntry(date: .now, base: base, target: target, currentRate: currentRate, history: history)
        } catch {
            let cachedHistory = RateCache.loadTimeSeries(base: base, target: target) ?? []
            let cachedRate = RateCache.loadCurrentRate(base: base, target: target) ?? cachedHistory.last?.rate ?? 0
            if cachedRate > 0 {
                return RateEntry(date: .now, base: base, target: target, currentRate: cachedRate, history: cachedHistory)
            }
            return .placeholder
        }
    }
}
