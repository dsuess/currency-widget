import Foundation

struct RateCache {
    private static let ratesKey = "cachedRates"
    private static let dateKey = "cachedDate"

    // MARK: - Legacy (host app)

    static func save(_ rates: [CurrencyRate]) {
        guard let data = try? JSONEncoder().encode(rates) else { return }
        UserDefaults.standard.set(data, forKey: ratesKey)
        UserDefaults.standard.set(Date(), forKey: dateKey)
    }

    static func load() -> [CurrencyRate]? {
        guard let data = UserDefaults.standard.data(forKey: ratesKey),
              let rates = try? JSONDecoder().decode([CurrencyRate].self, from: data)
        else { return nil }
        return rates
    }

    static func lastUpdated() -> Date? {
        UserDefaults.standard.object(forKey: dateKey) as? Date
    }

    // MARK: - Pair-specific time series (widget)

    private static func timeSeriesKey(base: String, target: String) -> String {
        "timeSeries_\(base)_\(target)"
    }

    private static func currentRateKey(base: String, target: String) -> String {
        "currentRate_\(base)_\(target)"
    }

    static func saveTimeSeries(_ points: [RateDataPoint], base: String, target: String) {
        guard let data = try? JSONEncoder().encode(points) else { return }
        UserDefaults.standard.set(data, forKey: timeSeriesKey(base: base, target: target))
    }

    static func loadTimeSeries(base: String, target: String) -> [RateDataPoint]? {
        guard let data = UserDefaults.standard.data(forKey: timeSeriesKey(base: base, target: target)),
              let points = try? JSONDecoder().decode([RateDataPoint].self, from: data)
        else { return nil }
        return points
    }

    static func saveCurrentRate(_ rate: Double, base: String, target: String) {
        UserDefaults.standard.set(rate, forKey: currentRateKey(base: base, target: target))
    }

    static func loadCurrentRate(base: String, target: String) -> Double? {
        let key = currentRateKey(base: base, target: target)
        return UserDefaults.standard.object(forKey: key) as? Double
    }
}
