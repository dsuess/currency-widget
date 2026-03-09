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
        let symbols = configuration.resolvedTargets

        do {
            let response = try await ExchangeRateService.fetchRates(base: base, symbols: symbols)
            let rates = response.rates
                .map { CurrencyRate(code: $0.key, rate: $0.value) }
                .sorted { $0.code < $1.code }
            RateCache.save(rates)
            return RateEntry(date: .now, base: response.base, rates: rates)
        } catch {
            let cached = RateCache.load() ?? RateEntry.placeholder.rates
            return RateEntry(date: .now, base: base, rates: cached)
        }
    }
}
