import Foundation
import WidgetKit

struct ExchangeRateResponse: Codable {
    let base: String
    let date: String
    let rates: [String: Double]
}

struct TimeSeriesResponse: Codable {
    let base: String
    let start_date: String
    let end_date: String
    let rates: [String: [String: Double]]
}

struct RateDataPoint: Identifiable, Codable {
    var id: Date { date }
    let date: Date
    let rate: Double
}

struct CurrencyRate: Identifiable, Codable {
    var id: String { code }
    let code: String
    let rate: Double
}

struct RateEntry: TimelineEntry {
    let date: Date
    let base: String
    let target: String
    let currentRate: Double
    let history: [RateDataPoint]

    static let placeholder: RateEntry = {
        let calendar = Calendar.current
        let today = Date()
        let history = (0..<365).reversed().compactMap { daysAgo -> RateDataPoint? in
            guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: today) else { return nil }
            let base = 1.0856
            let variation = sin(Double(daysAgo) * 0.1) * 0.03
            return RateDataPoint(date: date, rate: base + variation)
        }
        return RateEntry(
            date: .now,
            base: "EUR",
            target: "USD",
            currentRate: 1.0856,
            history: history
        )
    }()
}
