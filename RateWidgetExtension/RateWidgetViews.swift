import SwiftUI
import WidgetKit

struct SmallRateWidgetView: View {
    let entry: RateEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Base: \(entry.base)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            ForEach(entry.rates.prefix(3)) { rate in
                HStack {
                    Text(rate.code)
                        .font(.system(.caption, design: .monospaced, weight: .semibold))
                    Spacer()
                    Text(rate.rate, format: .number.precision(.fractionLength(2...4)))
                        .font(.system(.caption, design: .monospaced))
                }
            }

            Spacer(minLength: 0)

            Text(entry.date, style: .time)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct MediumRateWidgetView: View {
    let entry: RateEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Base: \(entry.base)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            let columns = stride(from: 0, to: entry.rates.count, by: 3).map {
                Array(entry.rates.prefix(6).dropFirst($0).prefix(3))
            }

            HStack(alignment: .top, spacing: 16) {
                ForEach(columns, id: \.first?.code) { column in
                    VStack(spacing: 4) {
                        ForEach(column) { rate in
                            HStack {
                                Text(rate.code)
                                    .font(.system(.caption, design: .monospaced, weight: .semibold))
                                Spacer()
                                Text(rate.rate, format: .number.precision(.fractionLength(2...4)))
                                    .font(.system(.caption, design: .monospaced))
                            }
                        }
                    }
                }
            }

            Spacer(minLength: 0)

            Text(entry.date, style: .time)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}
