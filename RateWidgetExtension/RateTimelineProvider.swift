import WidgetKit

struct RateTimelineProvider: TimelineProvider {
    typealias Entry = RateEntry

    func placeholder(in context: Context) -> RateEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (RateEntry) -> Void) {
        if context.isPreview {
            completion(.placeholder)
            return
        }
        fetchEntry(completion: completion)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RateEntry>) -> Void) {
        fetchEntry { entry in
            let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: entry.date)!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }

    private func fetchEntry(completion: @escaping (RateEntry) -> Void) {
        Task {
            do {
                let response = try await ExchangeRateService.fetchRates()
                let rates = response.rates
                    .map { CurrencyRate(code: $0.key, rate: $0.value) }
                    .sorted { $0.code < $1.code }
                RateCache.save(rates)
                let entry = RateEntry(date: .now, base: response.base, rates: rates)
                completion(entry)
            } catch {
                let cached = RateCache.load() ?? RateEntry.placeholder.rates
                let entry = RateEntry(date: .now, base: "EUR", rates: cached)
                completion(entry)
            }
        }
    }
}
