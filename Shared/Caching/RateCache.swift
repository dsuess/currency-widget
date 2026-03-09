import Foundation

struct RateCache {
    private static let ratesKey = "cachedRates"
    private static let dateKey = "cachedDate"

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
}
