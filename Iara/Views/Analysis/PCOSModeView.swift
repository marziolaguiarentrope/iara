import SwiftUI

struct PCOSModeView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Header
                    VStack(spacing: IaraSpacing.md) {
                        Text("🔬")
                            .font(.system(size: 56))

                        Text("Modo SOP")
                            .font(IaraFont.display())
                            .foregroundStyle(LinearGradient(
                                colors: [Color(red: 0.91, green: 0.33, blue: 0.48), Color(red: 0.61, green: 0.44, blue: 0.83)],
                                startPoint: .leading, endPoint: .trailing
                            ))

                        Text("Algoritmo adaptado para ciclos irregulares")
                            .font(IaraFont.body())
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, IaraSpacing.md)

                    // What is PCOS
                    PCOSInfoCard(
                        title: "O que é SOP?",
                        content: "A Síndrome dos Ovários Policísticos afeta 10–20% das mulheres em idade reprodutiva no Brasil. É marcada por ciclos irregulares, produção elevada de andrógenos e ovários com múltiplos cistos foliculares.",
                        icon: "info.circle.fill",
                        color: Color(red: 0.61, green: 0.44, blue: 0.83)
                    )

                    // How Iara adapts
                    PCOSInfoCard(
                        title: "Como a Iara adapta as previsões",
                        content: "O algoritmo padrão assume regularidade de ciclo. O Modo SOP usa a mediana dos seus ciclos (mais robusta a outliers) e depende mais dos dados fisiológicos — temperatura basal e muco cervical — para identificar a ovulação real.",
                        icon: "waveform.path.ecg",
                        color: Color(red: 0.91, green: 0.33, blue: 0.48)
                    )

                    // Tracking tips for PCOS
                    VStack(alignment: .leading, spacing: IaraSpacing.md) {
                        Text("Dicas de rastreamento para SOP")
                            .font(IaraFont.headline())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        VStack(spacing: IaraSpacing.sm) {
                            PCOSTip(icon: "thermometer.medium", text: "Meça a temperatura basal diariamente — é a forma mais confiável de detectar ovulação com ciclos irregulares")
                            PCOSTip(icon: "drop.halffull", text: "Observe o muco cervical — clara de ovo indica fertilidade máxima, independente do dia do ciclo")
                            PCOSTip(icon: "testtube.2", text: "Testes de LH podem ser positivos por mais tempo em SOP — combine com outros sinais")
                            PCOSTip(icon: "moon.zzz.fill", text: "Sono irregular afeta os hormônios — priorize consistência nos horários de dormir")
                            PCOSTip(icon: "figure.walk", text: "Exercício moderado melhora a sensibilidade à insulina, que influencia o ciclo")
                        }
                    }
                    .iaraCard()
                    .padding(.horizontal, IaraSpacing.md)

                    // Seek medical help
                    VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                        HStack {
                            Image(systemName: "cross.circle.fill")
                                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                            Text("Quando buscar ajuda médica")
                                .font(IaraFont.headline())
                                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        }

                        Text("Procure um ginecologista ou endocrinologista se:")
                            .font(IaraFont.body(14))
                            .foregroundColor(.secondary)

                        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                            BulletPoint("Seus ciclos variarem mais de 9 dias entre si")
                            BulletPoint("Você passar mais de 3 meses sem menstruar")
                            BulletPoint("Tiver acne severa, crescimento de pelos e queda de cabelo")
                            BulletPoint("Estiver tentando engravidar há mais de 12 meses")
                        }

                        Text("Exames para pedir pelo SUS: Ultrassom transvaginal, hormônios FSH/LH/estradiol, DHEA-S, testosterona total e insulina em jejum.")
                            .font(IaraFont.body(13))
                            .foregroundColor(.secondary)
                            .padding(.top, IaraSpacing.xs)
                    }
                    .iaraCard()
                    .padding(.horizontal, IaraSpacing.md)

                    Spacer(minLength: IaraSpacing.xl)
                }
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Modo SOP")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }
}

struct PCOSInfoCard: View {
    let title: String
    let content: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }
            Text(content)
                .font(IaraFont.body(14))
                .foregroundColor(.secondary)
        }
        .iaraCard()
        .padding(.horizontal, IaraSpacing.md)
    }
}

struct PCOSTip: View {
    let icon: String
    let text: String

    init(_ icon: String = "checkmark.circle.fill", _ text: String) {
        self.icon = icon
        self.text = text
    }

    var body: some View {
        HStack(alignment: .top, spacing: IaraSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.61, green: 0.44, blue: 0.83))
                .frame(width: 20)
                .padding(.top, 2)

            Text(text)
                .font(IaraFont.body(14))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
        }
    }
}

struct BulletPoint: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        HStack(alignment: .top, spacing: IaraSpacing.sm) {
            Circle()
                .fill(Color(red: 0.91, green: 0.33, blue: 0.48))
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            Text(text)
                .font(IaraFont.body(14))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
        }
    }
}
