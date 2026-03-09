import AppIntents
import WidgetKit

struct RateConfigurationIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure Exchange Rates"
    static let description = IntentDescription("Choose which currencies to display.")

    @Parameter(title: "Base Currency")
    var baseCurrency: CurrencyAppEntity?

    @Parameter(title: "Target Currencies", size: [.systemSmall: 3, .systemMedium: 6])
    var targetCurrencies: [CurrencyAppEntity]?

    static var parameterSummary: some ParameterSummary {
        Summary("Show rates from \(\.$baseCurrency)") {
            \.$targetCurrencies
        }
    }

    var resolvedBase: String {
        baseCurrency?.id ?? "EUR"
    }

    var resolvedTargets: [String] {
        let targets = targetCurrencies ?? []
        if targets.isEmpty {
            return ["USD", "GBP", "JPY", "CHF", "CAD", "AUD"]
        }
        return targets.map(\.id)
    }
}
