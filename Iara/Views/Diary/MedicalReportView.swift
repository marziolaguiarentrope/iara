import SwiftUI
import SwiftData

struct MedicalReportView: View {

    @Environment(\.dismiss) private var dismiss
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query private var profiles: [UserProfile]
    @State private var reportPeriod: ReportPeriod = .threeMonths
    @State private var includeTemperature = true
    @State private var includeMucus = true
    @State private var includeSymptoms = true
    @State private var includeMoods = true
    @State private var shareSheet = false

    private var profile: UserProfile? { profiles.first }

    enum ReportPeriod: String, CaseIterable {
        case oneMonth = "1 mês"
        case threeMonths = "3 meses"
        case sixMonths = "6 meses"
        case oneYear = "12 meses"

        var days: Int {
            switch self {
            case .oneMonth: return 30
            case .threeMonths: return 90
            case .sixMonths: return 180
            case .oneYear: return 365
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Header
                    VStack(spacing: IaraSpacing.sm) {
                        Image(systemName: "doc.richtext.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(LinearGradient(
                                colors: [Color(red: 0.42, green: 0.72, blue: 0.96), Color(red: 0.61, green: 0.44, blue: 0.83)],
                                startPoint: .top, endPoint: .bottom
                            ))

                        Text("Relatório para Médica")
                            .font(IaraFont.title())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        Text("Gere um relatório completo do seu ciclo para compartilhar com sua profissional de saúde")
                            .font(IaraFont.body())
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, IaraSpacing.md)

                    // Period selection
                    VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                        Text("Período do relatório")
                            .font(IaraFont.headline())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        HStack(spacing: IaraSpacing.sm) {
                            ForEach(ReportPeriod.allCases, id: \.self) { period in
                                Button {
                                    reportPeriod = period
                                } label: {
                                    Text(period.rawValue)
                                        .font(IaraFont.caption(13))
                                        .fontWeight(.medium)
                                        .foregroundColor(reportPeriod == period ? .white : Color(red: 0.10, green: 0.10, blue: 0.18))
                                        .padding(.horizontal, IaraSpacing.md)
                                        .padding(.vertical, IaraSpacing.sm)
                                        .background(reportPeriod == period ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.white)
                                        .clipShape(Capsule())
                                        .shadow(color: .black.opacity(0.06), radius: 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .iaraCard()
                    .padding(.horizontal, IaraSpacing.md)

                    // Content options
                    VStack(alignment: .leading, spacing: IaraSpacing.md) {
                        Text("Incluir no relatório")
                            .font(IaraFont.headline())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        VStack(spacing: IaraSpacing.sm) {
                            ReportToggle(title: "Temperatura Basal", icon: "thermometer.medium", isOn: $includeTemperature)
                            ReportToggle(title: "Muco Cervical", icon: "drop.halffull", isOn: $includeMucus)
                            ReportToggle(title: "Sintomas", icon: "bolt.fill", isOn: $includeSymptoms)
                            ReportToggle(title: "Humor e Energia", icon: "face.smiling.fill", isOn: $includeMoods)
                        }
                    }
                    .iaraCard()
                    .padding(.horizontal, IaraSpacing.md)

                    // Preview stats
                    ReportPreviewCard(
                        logs: filteredLogs,
                        profile: profile,
                        period: reportPeriod
                    )
                    .padding(.horizontal, IaraSpacing.md)

                    // Generate button
                    IaraPrimaryButton(
                        title: "Gerar relatório PDF",
                        action: { generateReport() }
                    )
                    .padding(.horizontal, IaraSpacing.md)

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(.top, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Relatório Médico")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private var filteredLogs: [DailyLog] {
        let cutoff = Date().adding(days: -reportPeriod.days)
        return logs.filter { $0.date >= cutoff }
    }

    private func generateReport() {
        // PDF generation would be implemented here using PDFKit
        // For the foundation, we show a share sheet placeholder
        IaraHaptic.success()
        shareSheet = true
    }
}

struct ReportToggle: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                .frame(width: 24)

            Text(title)
                .font(IaraFont.body())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            Spacer()

            Toggle("", isOn: $isOn)
                .tint(Color(red: 0.91, green: 0.33, blue: 0.48))
                .labelsHidden()
        }
    }
}

struct ReportPreviewCard: View {
    let logs: [DailyLog]
    let profile: UserProfile?
    let period: MedicalReportView.ReportPeriod

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Resumo do relatório")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            VStack(spacing: IaraSpacing.sm) {
                ReportStatRow(label: "Período", value: period.rawValue)
                ReportStatRow(label: "Registros", value: "\(logs.count) dias")
                ReportStatRow(label: "Dias com menstruação", value: "\(logs.filter { $0.hasMenstruation }.count)")
                ReportStatRow(label: "Temperaturas registradas", value: "\(logs.compactMap { $0.basalTemperature }.count)")
                ReportStatRow(label: "Paciente", value: profile?.name ?? "—")
                ReportStatRow(label: "Ciclo médio", value: "\(profile?.averageCycleLength ?? 28) dias")
            }
        }
        .iaraCard()
    }
}

struct ReportStatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(IaraFont.body(14))
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(IaraFont.body(14))
                .fontWeight(.medium)
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
        }
    }
}
