import SwiftUI
import SwiftData

struct OvulationTestView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var logs: [DailyLog]
    @State private var selectedResult: OvulationTestResult?
    @State private var showImagePicker = false

    private var todayLog: DailyLog? {
        logs.first { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.xl) {

                    // Header
                    VStack(spacing: IaraSpacing.md) {
                        Text("🧪")
                            .font(.system(size: 56))

                        Text("Teste de Ovulação")
                            .font(IaraFont.title())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        Text("Registre o resultado do seu teste de LH para melhorar as previsões.")
                            .font(IaraFont.body())
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    // Result selection
                    VStack(spacing: IaraSpacing.md) {
                        Text("Qual foi o resultado?")
                            .font(IaraFont.headline())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        ForEach(OvulationTestResult.allCases, id: \.self) { result in
                            OvulationResultCard(
                                result: result,
                                isSelected: selectedResult == result,
                                action: { selectedResult = result }
                            )
                        }
                    }
                    .padding(.horizontal, IaraSpacing.md)

                    // How to interpret
                    OvulationTestGuideCard()
                        .padding(.horizontal, IaraSpacing.md)

                    // Save button
                    IaraPrimaryButton(
                        title: "Salvar resultado",
                        action: saveResult,
                        isDisabled: selectedResult == nil
                    )
                    .padding(.horizontal, IaraSpacing.md)

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(.top, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Teste de Ovulação")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private func saveResult() {
        guard let result = selectedResult else { return }
        let log = todayLog ?? DailyLog(date: Date().startOfDay)
        log.ovulationTestResult = result.rawValue
        if todayLog == nil { context.insert(log) }
        try? context.save()
        IaraHaptic.success()
        dismiss()
    }
}

struct OvulationResultCard: View {
    let result: OvulationTestResult
    let isSelected: Bool
    let action: () -> Void

    private var color: Color {
        switch result {
        case .negative: return .gray
        case .positive: return Color(red: 0.88, green: 0.36, blue: 0.48)
        case .veryPositive: return Color(red: 0.32, green: 0.79, blue: 0.55)
        }
    }

    private var description: String {
        switch result {
        case .negative: return "A linha do teste é mais clara que a de controle. Ainda não é o pico."
        case .positive: return "A linha do teste é igual ou mais escura que a de controle. Pico próximo!"
        case .veryPositive: return "Linha muito intensa. Ovulação deve ocorrer em 24-36 horas! 🥚"
        }
    }

    var body: some View {
        Button(action: {
            IaraHaptic.light()
            action()
        }) {
            HStack(spacing: IaraSpacing.md) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color : color.opacity(0.1))
                        .frame(width: 44, height: 44)

                    Circle()
                        .fill(isSelected ? Color.white : color)
                        .frame(width: 16, height: 16)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(result.displayName)
                        .font(IaraFont.headline(15))
                        .foregroundColor(isSelected ? color : Color(red: 0.10, green: 0.10, blue: 0.18))

                    Text(description)
                        .font(IaraFont.body(13))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer()
            }
            .padding(IaraSpacing.md)
            .background(isSelected ? color.opacity(0.1) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: IaraRadius.lg)
                    .strokeBorder(isSelected ? color : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.05), radius: 8)
        }
        .buttonStyle(.plain)
    }
}

struct OvulationTestGuideCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Como interpretar o teste")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                GuideStep(number: 1, text: "Compare a linha do teste (T) com a linha de controle (C)")
                GuideStep(number: 2, text: "Linha T mais clara = negativo")
                GuideStep(number: 3, text: "Linha T igual ou mais escura = positivo (pico de LH)")
                GuideStep(number: 4, text: "Após o pico positivo, a ovulação ocorre em 24-36h")
                GuideStep(number: 5, text: "Faça o teste sempre no mesmo horário (preferencialmente 14h-20h)")
            }

            Text("💡 Em SOP, o LH pode ficar elevado por mais dias. Combine com temperatura basal para confirmar a ovulação.")
                .font(IaraFont.body(13))
                .foregroundColor(.secondary)
                .padding(IaraSpacing.sm)
                .background(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
        }
        .iaraCard()
    }
}
