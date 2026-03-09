import SwiftUI

struct ContentView: View {
    @State private var rates: [CurrencyRate] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                ProgressView("Loading rates…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage {
                VStack(spacing: 8) {
                    Text("Failed to load rates")
                        .font(.headline)
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Retry") { Task { await loadRates() } }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(rates) { rate in
                    HStack {
                        Text(rate.code)
                            .font(.system(.body, design: .monospaced, weight: .semibold))
                        Spacer()
                        Text(rate.rate, format: .number.precision(.fractionLength(2...4)))
                            .font(.system(.body, design: .monospaced))
                    }
                }
            }
        }
        .frame(minWidth: 280, minHeight: 300)
        .task { await loadRates() }
    }

    private func loadRates() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await ExchangeRateService.fetchRates()
            rates = response.rates
                .map { CurrencyRate(code: $0.key, rate: $0.value) }
                .sorted { $0.code < $1.code }
            RateCache.save(rates)
        } catch {
            if let cached = RateCache.load() {
                rates = cached
            } else {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}
