import Foundation

enum ExchangeRateError: Error {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
}

struct ExchangeRateService {
    private static let apiBase = "https://api.frankfurter.dev/v1"
    private static let defaultSymbols = ["USD", "GBP", "JPY", "CHF", "CAD", "AUD"]

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    static func fetchRates(
        base: String = "EUR",
        symbols: [String] = defaultSymbols
    ) async throws -> ExchangeRateResponse {
        let symbolsParam = symbols.joined(separator: ",")
        guard let url = URL(string: "\(apiBase)/latest?base=\(base)&symbols=\(symbolsParam)") else {
            throw ExchangeRateError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ExchangeRateResponse.self, from: data)
        return response
    }

    static func fetchTimeSeries(
        base: String,
        symbol: String,
        from: Date,
        to: Date
    ) async throws -> [RateDataPoint] {
        let fromStr = dateFormatter.string(from: from)
        let toStr = dateFormatter.string(from: to)
        guard let url = URL(string: "\(apiBase)/\(fromStr)..\(toStr)?base=\(base)&symbols=\(symbol)") else {
            throw ExchangeRateError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TimeSeriesResponse.self, from: data)

        return response.rates.compactMap { (dateString, rateMap) -> RateDataPoint? in
            guard let rate = rateMap[symbol],
                  let date = dateFormatter.date(from: dateString) else { return nil }
            return RateDataPoint(date: date, rate: rate)
        }.sorted { $0.date < $1.date }
    }

    static func fetchTrailingYearSeries(
        base: String,
        symbol: String
    ) async throws -> (currentRate: Double, history: [RateDataPoint]) {
        let now = Date()
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .year, value: -1, to: now) ?? now

        let history = try await fetchTimeSeries(base: base, symbol: symbol, from: startDate, to: now)
        let currentRate = history.last?.rate ?? 0
        return (currentRate: currentRate, history: history)
    }
}
