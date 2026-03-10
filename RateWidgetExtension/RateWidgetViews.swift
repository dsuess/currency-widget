import SwiftUI
import WidgetKit
import Charts

struct SmallRateWidgetView: View {
    let entry: RateEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("1 \(entry.base) = \(entry.currentRate, specifier: "%.2f") \(entry.target)")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(.white)

            if !entry.history.isEmpty {
                Chart(entry.history) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Rate", point.rate)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(trendColor)
                    .lineStyle(StrokeStyle(lineWidth: 2))

                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Rate", point.rate)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        .linearGradient(
                            colors: [trendColor.opacity(0.2), trendColor.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .chartYScale(domain: yDomain)
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
            }

            Spacer(minLength: 0)

            Text(entry.date, style: .time)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .containerBackground(for: .widget) {
            Color.black
        }
    }

    private var trendColor: Color {
        guard let first = entry.history.first?.rate,
              let last = entry.history.last?.rate else { return .blue }
        return last >= first ? .green : .red
    }

    private var yDomain: ClosedRange<Double> {
        paddedYDomain(for: entry.history)
    }
}

struct MediumRateWidgetView: View {
    let entry: RateEntry

    var body: some View {
        HStack(spacing: 12) {
            // Left side: rate info
            VStack(alignment: .leading, spacing: 4) {
                Text("1 \(entry.base) = \(entry.currentRate, specifier: "%.2f") \(entry.target)")
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)

                if let yearChange = yearPercentChange {
                    Text(yearChange, format: .number.precision(.fractionLength(2)).sign(strategy: .always()))
                        .font(.system(.caption, design: .monospaced, weight: .medium))
                        .foregroundStyle(yearChange >= 0 ? .green : .red)
                    + Text("%")
                        .font(.system(.caption, design: .monospaced, weight: .medium))
                        .foregroundStyle(yearChange >= 0 ? .green : .red)
                }

                Spacer(minLength: 0)

                Text(entry.date, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: 100)

            // Right side: chart
            if !entry.history.isEmpty {
                Chart(entry.history) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Rate", point.rate)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(trendColor)
                    .lineStyle(StrokeStyle(lineWidth: 2))

                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Rate", point.rate)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        .linearGradient(
                            colors: [trendColor.opacity(0.2), trendColor.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .chartYScale(domain: yDomain)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .month)) { value in
                        AxisValueLabel(format: .dateTime.month(.abbreviated))
                            .font(.system(size: 8))
                            .foregroundStyle(.secondary)
                    }
                }
                .chartYAxis(.hidden)
            }
        }
        .containerBackground(for: .widget) {
            Color.black
        }
    }

    private var trendColor: Color {
        guard let first = entry.history.first?.rate,
              let last = entry.history.last?.rate else { return .blue }
        return last >= first ? .green : .red
    }

    private var yDomain: ClosedRange<Double> {
        paddedYDomain(for: entry.history)
    }

    private var yearPercentChange: Double? {
        guard let first = entry.history.first?.rate, first > 0 else { return nil }
        return ((entry.currentRate - first) / first) * 100
    }
}

private func paddedYDomain(for history: [RateDataPoint]) -> ClosedRange<Double> {
    let rates = history.map(\.rate)
    let min = rates.min() ?? 0
    let max = rates.max() ?? 1
    let padding = (max - min) * 0.1
    return (min - padding)...(max + padding)
}
