import Foundation
import WidgetKit

struct ExchangeRateResponse: Codable {
    let base: String
    let date: String
    let rates: [String: Double]
}

struct CurrencyRate: Identifiable, Codable {
    var id: String { code }
    let code: String
    let rate: Double
}

struct RateEntry: TimelineEntry {
    let date: Date
    let base: String
    let rates: [CurrencyRate]

    static let placeholder = RateEntry(
        date: .now,
        base: "EUR",
        rates: [
            CurrencyRate(code: "USD", rate: 1.0856),
            CurrencyRate(code: "GBP", rate: 0.8562),
            CurrencyRate(code: "JPY", rate: 161.42),
            CurrencyRate(code: "CHF", rate: 0.9412),
            CurrencyRate(code: "CAD", rate: 1.4723),
            CurrencyRate(code: "AUD", rate: 1.6584),
        ]
    )
}
