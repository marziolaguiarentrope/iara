import SwiftUI
import Charts

struct BasalTemperatureChartView: View {

    let logs: [DailyLog]

    private var bbtData: [(date: Date, temp: Double)] {
        logs
            .compactMap { log -> (Date, Double)? in
                guard let temp = log.basalTemperature else { return nil }
                return (log.date, temp)
            }
            .sorted { $0.0 < $1.0 }
            .suffix(30)
            .map { ($0.0, $0.1) }
    }

    private var coverlineTemp: Double? {
        guard bbtData.count >= 6 else { return nil }
        let priorTemps = bbtData.prefix(Int(Double(bbtData.count) * 0.5)).map { $0.temp }
        return priorTemps.reduce(0, +) / Double(priorTemps.count) + 0.2
    }

    var body: some View {
        ScrollView {
            VStack(spacing: IaraSpacing.lg) {

                // Header
                VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                    Text("Temperatura Basal Corporal")
                        .font(IaraFont.title())
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                    Text("Últimos 30 dias de registros")
                        .font(IaraFont.body())
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, IaraSpacing.md)

                // Chart
                if bbtData.isEmpty {
                    IaraEmptyState(
                        icon: "thermometer.medium",
                        title: "Nenhuma temperatura registrada",
                        subtitle: "Registre sua temperatura basal diariamente antes de se levantar para ver o gráfico aqui."
                    )
                    .padding(IaraSpacing.xl)
                } else {
                    BBTChart(data: bbtData, coverline: coverlineTemp)
                        .padding(.horizontal, IaraSpacing.md)
                }

                // Coverline explanation
                if let coverline = coverlineTemp {
                    VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                        HStack {
                            Rectangle()
                                .fill(Color(red: 0.91, green: 0.33, blue: 0.48))
                                .frame(width: 20, height: 2)
                                .overlay(
                                    Rectangle()
                                        .stroke(style: StrokeStyle(dash: [4]))
                                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                                )

                            Text("Linha de cobertura: \(String(format: "%.2f", coverline))°C")
                                .font(IaraFont.body(14))
                                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        }

                        Text("Quando sua temperatura sobe e permanece acima da linha de cobertura por 3 dias consecutivos, a ovulação provavelmente já ocorreu.")
                            .font(IaraFont.body(13))
                            .foregroundColor(.secondary)
                    }
                    .iaraCard()
                    .padding(.horizontal, IaraSpacing.md)
                }

                // How to measure guide
                HowToMeasureBBTCard()
                    .padding(.horizontal, IaraSpacing.md)

                Spacer(minLength: IaraSpacing.xl)
            }
            .padding(.top, IaraSpacing.md)
        }
        .background(Color(red: 0.98, green: 0.97, blue: 0.99))
        .navigationTitle("Temperatura Basal")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - BBT Chart

struct BBTChart: View {
    let data: [(date: Date, temp: Double)]
    let coverline: Double?

    private var minTemp: Double { (data.map { $0.temp }.min() ?? 36.0) - 0.1 }
    private var maxTemp: Double { (data.map { $0.temp }.max() ?? 37.0) + 0.1 }

    var body: some View {
        Chart {
            ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                LineMark(
                    x: .value("Data", point.date),
                    y: .value("Temperatura", point.temp)
                )
                .foregroundStyle(Color(red: 0.61, green: 0.44, blue: 0.83))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Data", point.date),
                    y: .value("Temperatura", point.temp)
                )
                .foregroundStyle(Color(red: 0.61, green: 0.44, blue: 0.83))
                .symbolSize(40)
            }

            if let coverline {
                RuleMark(y: .value("Linha de Cobertura", coverline))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5]))
                    .foregroundStyle(Color(red: 0.91, green: 0.33, blue: 0.48).opacity(0.7))
                    .annotation(position: .trailing) {
                        Text("CL")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                    }
            }
        }
        .chartYScale(domain: minTemp...maxTemp)
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 5)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.defaultDigits), centered: true)
                    .font(.system(size: 10))
                AxisGridLine()
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let temp = value.as(Double.self) {
                        Text(String(format: "%.1f", temp))
                            .font(.system(size: 10))
                    }
                }
                AxisGridLine()
            }
        }
        .frame(height: 220)
        .padding(IaraSpacing.md)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
        .shadow(color: .black.opacity(0.06), radius: 10)
    }
}

// MARK: - How to Measure Guide

struct HowToMeasureBBTCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Como medir corretamente")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                GuideStep(number: 1, text: "Use um termômetro basal (2 casas decimais)")
                GuideStep(number: 2, text: "Meça ANTES de se levantar, falar ou comer")
                GuideStep(number: 3, text: "Após pelo menos 3h de sono contínuo")
                GuideStep(number: 4, text: "Sempre no mesmo horário (±30 min)")
                GuideStep(number: 5, text: "Registre imediatamente na Iara")
            }
        }
        .iaraCard()
    }
}

struct GuideStep: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: IaraSpacing.sm) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.5))
                    .frame(width: 24, height: 24)
                Text("\(number)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
            }

            Text(text)
                .font(IaraFont.body(14))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
        }
    }
}
