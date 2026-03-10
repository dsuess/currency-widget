import SwiftUI
import Charts

struct ContentView: View {
    @State private var base = "EUR"
    @State private var target = "USD"
    @State private var currentRate: Double = 0
    @State private var history: [RateDataPoint] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    private var trendColor: Color {
        guard let first = history.first?.rate,
              let last = history.last?.rate else { return .blue }
        return last >= first ? .green : .red
    }

    private var yDomain: ClosedRange<Double> {
        let rates = history.map(\.rate)
        let min = rates.min() ?? 0
        let max = rates.max() ?? 1
        let padding = (max - min) * 0.1
        return (min - padding)...(max + padding)
    }

    private var yearPercentChange: Double? {
        guard let first = history.first?.rate, first > 0 else { return nil }
        return ((currentRate - first) / first) * 100
    }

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
                    Button("Retry") { Task { await loadData() } }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    // Header
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("1 \(base) = \(currentRate, specifier: "%.2f") \(target)")
                                .font(.system(.title, design: .rounded, weight: .semibold))

                            if let yearChange = yearPercentChange {
                                HStack(spacing: 2) {
                                    Image(systemName: yearChange >= 0 ? "arrow.up.right" : "arrow.down.right")
                                    Text("\(yearChange, specifier: "%+.2f")%")
                                }
                                .font(.system(.body, design: .monospaced, weight: .medium))
                                .foregroundStyle(yearChange >= 0 ? .green : .red)
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal)

                    // Chart
                    if !history.isEmpty {
                        Chart(history) { point in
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
                            AxisMarks(values: .stride(by: .month)) { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                    .foregroundStyle(Color.white.opacity(0.1))
                                AxisValueLabel(format: .dateTime.month(.abbreviated))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .chartYAxis {
                            AxisMarks { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                    .foregroundStyle(Color.white.opacity(0.1))
                                AxisValueLabel()
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.top)
            }
        }
        .frame(minWidth: 380, minHeight: 300)
        .background(Color.black)
        .preferredColorScheme(.dark)
        .task { await loadData() }
    }

    private func loadData() async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await ExchangeRateService.fetchTrailingYearSeries(base: base, symbol: target)
            currentRate = result.currentRate
            history = result.history
            RateCache.saveTimeSeries(history, base: base, target: target)
            RateCache.saveCurrentRate(currentRate, base: base, target: target)
        } catch {
            if let cached = RateCache.loadTimeSeries(base: base, target: target) {
                history = cached
                currentRate = RateCache.loadCurrentRate(base: base, target: target) ?? cached.last?.rate ?? 0
            } else {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}
