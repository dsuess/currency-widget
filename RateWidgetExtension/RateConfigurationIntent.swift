import AppIntents
import WidgetKit

struct RateConfigurationIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure Exchange Rate"
    static let description = IntentDescription("Choose which currency pair to display.")

    @Parameter(title: "Base Currency")
    var baseCurrency: CurrencyAppEntity?

    @Parameter(title: "Target Currency")
    var targetCurrency: CurrencyAppEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Show \(\.$baseCurrency) to \(\.$targetCurrency)")
    }

    var resolvedBase: String {
        baseCurrency?.id ?? "EUR"
    }

    var resolvedTarget: String {
        targetCurrency?.id ?? "USD"
    }
}
