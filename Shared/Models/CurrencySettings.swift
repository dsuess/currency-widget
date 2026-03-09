import AppIntents

struct CurrencyAppEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Currency")
    static let defaultQuery = CurrencyQuery()

    let id: String
    let displayName: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(displayName) (\(id))")
    }

    static let allCurrencies: [CurrencyAppEntity] = [
        CurrencyAppEntity(id: "AUD", displayName: "Australian Dollar"),
        CurrencyAppEntity(id: "BGN", displayName: "Bulgarian Lev"),
        CurrencyAppEntity(id: "BRL", displayName: "Brazilian Real"),
        CurrencyAppEntity(id: "CAD", displayName: "Canadian Dollar"),
        CurrencyAppEntity(id: "CHF", displayName: "Swiss Franc"),
        CurrencyAppEntity(id: "CNY", displayName: "Chinese Yuan"),
        CurrencyAppEntity(id: "CZK", displayName: "Czech Koruna"),
        CurrencyAppEntity(id: "DKK", displayName: "Danish Krone"),
        CurrencyAppEntity(id: "EUR", displayName: "Euro"),
        CurrencyAppEntity(id: "GBP", displayName: "British Pound"),
        CurrencyAppEntity(id: "HKD", displayName: "Hong Kong Dollar"),
        CurrencyAppEntity(id: "HUF", displayName: "Hungarian Forint"),
        CurrencyAppEntity(id: "IDR", displayName: "Indonesian Rupiah"),
        CurrencyAppEntity(id: "ILS", displayName: "Israeli Shekel"),
        CurrencyAppEntity(id: "INR", displayName: "Indian Rupee"),
        CurrencyAppEntity(id: "ISK", displayName: "Icelandic Króna"),
        CurrencyAppEntity(id: "JPY", displayName: "Japanese Yen"),
        CurrencyAppEntity(id: "KRW", displayName: "South Korean Won"),
        CurrencyAppEntity(id: "MXN", displayName: "Mexican Peso"),
        CurrencyAppEntity(id: "MYR", displayName: "Malaysian Ringgit"),
        CurrencyAppEntity(id: "NOK", displayName: "Norwegian Krone"),
        CurrencyAppEntity(id: "NZD", displayName: "New Zealand Dollar"),
        CurrencyAppEntity(id: "PHP", displayName: "Philippine Peso"),
        CurrencyAppEntity(id: "PLN", displayName: "Polish Zloty"),
        CurrencyAppEntity(id: "RON", displayName: "Romanian Leu"),
        CurrencyAppEntity(id: "SEK", displayName: "Swedish Krona"),
        CurrencyAppEntity(id: "SGD", displayName: "Singapore Dollar"),
        CurrencyAppEntity(id: "THB", displayName: "Thai Baht"),
        CurrencyAppEntity(id: "TRY", displayName: "Turkish Lira"),
        CurrencyAppEntity(id: "USD", displayName: "US Dollar"),
        CurrencyAppEntity(id: "ZAR", displayName: "South African Rand"),
    ]

    static func entity(for code: String) -> CurrencyAppEntity? {
        allCurrencies.first { $0.id == code }
    }
}

struct CurrencyQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [CurrencyAppEntity] {
        CurrencyAppEntity.allCurrencies.filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [CurrencyAppEntity] {
        CurrencyAppEntity.allCurrencies
    }

    func defaultResult() async -> CurrencyAppEntity? {
        CurrencyAppEntity.entity(for: "EUR")
    }
}
