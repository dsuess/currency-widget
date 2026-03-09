import Foundation

enum ExchangeRateError: Error {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
}

struct ExchangeRateService {
    private static let baseURL = "https://api.frankfurter.dev/v1/latest"
    private static let defaultSymbols = ["USD", "GBP", "JPY", "CHF", "CAD", "AUD"]

    static func fetchRates(
        base: String = "EUR",
        symbols: [String] = defaultSymbols
    ) async throws -> ExchangeRateResponse {
        let symbolsParam = symbols.joined(separator: ",")
        guard let url = URL(string: "\(baseURL)?base=\(base)&symbols=\(symbolsParam)") else {
            throw ExchangeRateError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ExchangeRateResponse.self, from: data)
        return response
    }
}
