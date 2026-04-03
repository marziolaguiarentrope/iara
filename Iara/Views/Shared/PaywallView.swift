import SwiftUI
import StoreKit

struct PaywallView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var selectedPlan: SelectedPlan = .annual
    @State private var isPurchasing = false
    @State private var isRestoring = false

    enum SelectedPlan {
        case monthly, annual
    }

    private let features: [PaywallFeature] = [
        PaywallFeature(icon: "waveform.path.ecg", title: "Previsão por IA", subtitle: "Algoritmo adaptado ao seu corpo, mais preciso a cada ciclo"),
        PaywallFeature(icon: "thermometer.medium", title: "Gráfico de Temperatura Basal", subtitle: "Visualize sua ovulação com confirmação científica"),
        PaywallFeature(icon: "heart.circle.fill", title: "Modo TTC Completo", subtitle: "Notificações de pico fértil e leitura de testes de ovulação"),
        PaywallFeature(icon: "figure.maternity", title: "Modo Gravidez", subtitle: "Acompanhamento semana a semana com desenvolvimento afetivo"),
        PaywallFeature(icon: "drop.halffull", title: "Modo SOP Adaptativo", subtitle: "Algoritmo específico para ciclos irregulares"),
        PaywallFeature(icon: "doc.richtext.fill", title: "Relatório para Médica", subtitle: "PDF completo do seu histórico para compartilhar"),
        PaywallFeature(icon: "bubble.left.and.bubble.right.fill", title: "Pergunte à Iara", subtitle: "Chatbot educacional sobre saúde reprodutiva")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {

                    // Header
                    PaywallHeader()

                    // Feature list
                    VStack(spacing: IaraSpacing.sm) {
                        ForEach(features, id: \.title) { feature in
                            PaywallFeatureRow(feature: feature)
                        }
                    }
                    .padding(.horizontal, IaraSpacing.md)
                    .padding(.vertical, IaraSpacing.lg)

                    // Plan selection
                    VStack(spacing: IaraSpacing.md) {
                        Text("Escolha seu plano")
                            .font(IaraFont.headline())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        HStack(spacing: IaraSpacing.md) {
                            // Annual (recommended)
                            PlanCard(
                                title: "Anual",
                                price: appViewModel.subscriptionService.annualPriceString,
                                perMonth: "só R$ 6,65/mês",
                                badge: "Melhor valor",
                                isSelected: selectedPlan == .annual,
                                action: { selectedPlan = .annual }
                            )

                            // Monthly
                            PlanCard(
                                title: "Mensal",
                                price: appViewModel.subscriptionService.monthlyPriceString,
                                perMonth: "por mês",
                                badge: nil,
                                isSelected: selectedPlan == .monthly,
                                action: { selectedPlan = .monthly }
                            )
                        }
                        .padding(.horizontal, IaraSpacing.md)
                    }

                    // CTA
                    VStack(spacing: IaraSpacing.md) {
                        IaraPrimaryButton(
                            title: "Começar 7 dias grátis",
                            action: { purchase() },
                            isLoading: isPurchasing
                        )
                        .padding(.horizontal, IaraSpacing.md)

                        Text("Cancele quando quiser. Sem compromisso.")
                            .font(IaraFont.caption(12))
                            .foregroundColor(.secondary)

                        Button {
                            restore()
                        } label: {
                            Text(isRestoring ? "Restaurando..." : "Restaurar compras")
                                .font(IaraFont.body(14))
                                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        }
                        .disabled(isRestoring)
                    }
                    .padding(.vertical, IaraSpacing.lg)

                    // Legal
                    VStack(spacing: IaraSpacing.xs) {
                        Text("A assinatura é cobrada automaticamente via App Store. Os preços podem variar por região e câmbio. A renovação automática pode ser cancelada a qualquer momento nas configurações da App Store.")
                            .font(IaraFont.caption(11))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, IaraSpacing.lg)

                        HStack(spacing: IaraSpacing.md) {
                            Link("Termos de Uso", destination: URL(string: "https://iara.app/termos")!)
                            Link("Privacidade", destination: URL(string: "https://iara.app/privacidade")!)
                        }
                        .font(IaraFont.caption(11))
                        .foregroundColor(.secondary)
                    }
                    .padding(.bottom, IaraSpacing.xl)
                }
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    private func purchase() {
        Task {
            isPurchasing = true
            let product = selectedPlan == .annual
                ? appViewModel.subscriptionService.annualProduct
                : appViewModel.subscriptionService.monthlyProduct

            guard let product else {
                isPurchasing = false
                return
            }

            do {
                let success = try await appViewModel.subscriptionService.purchase(product)
                if success { dismiss() }
            } catch {
                print("[PaywallView] Purchase error: \(error)")
            }
            isPurchasing = false
        }
    }

    private func restore() {
        Task {
            isRestoring = true
            await appViewModel.subscriptionService.restore()
            isRestoring = false
            if appViewModel.subscriptionService.isPremium { dismiss() }
        }
    }
}

// MARK: - Paywall Header

struct PaywallHeader: View {
    var body: some View {
        ZStack {
            LinearGradient.iaraGradient.ignoresSafeArea()

            VStack(spacing: IaraSpacing.md) {
                Text("🌸")
                    .font(.system(size: 56))

                Text("Iara Pro")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("O app de saúde reprodutiva completo,\nfeito para você.")
                    .font(IaraFont.body())
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)

                Text("7 dias grátis, depois R$ 17,90/mês")
                    .font(IaraFont.caption(13))
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.horizontal, IaraSpacing.md)
                    .padding(.vertical, IaraSpacing.xs)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Capsule())
            }
            .padding(.vertical, IaraSpacing.xxl)
        }
        .frame(height: 260)
    }
}

// MARK: - Feature Row

struct PaywallFeature {
    let icon: String
    let title: String
    let subtitle: String
}

struct PaywallFeatureRow: View {
    let feature: PaywallFeature

    var body: some View {
        HStack(spacing: IaraSpacing.md) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.4))
                    .frame(width: 44, height: 44)

                Image(systemName: feature.icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(feature.title)
                    .font(IaraFont.headline(15))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                Text(feature.subtitle)
                    .font(IaraFont.body(13))
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Color(red: 0.32, green: 0.79, blue: 0.55))
        }
        .padding(IaraSpacing.sm)
    }
}

// MARK: - Plan Card

struct PlanCard: View {
    let title: String
    let price: String
    let perMonth: String
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            IaraHaptic.light()
            action()
        }) {
            VStack(spacing: IaraSpacing.sm) {
                if let badge {
                    Text(badge)
                        .font(IaraFont.caption(11))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, IaraSpacing.sm)
                        .padding(.vertical, 3)
                        .background(LinearGradient.iaraGradient)
                        .clipShape(Capsule())
                } else {
                    Spacer().frame(height: 22)
                }

                Text(title)
                    .font(IaraFont.headline())
                    .foregroundColor(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18))

                Text(price)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18))

                Text(perMonth)
                    .font(IaraFont.caption(12))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(IaraSpacing.md)
            .background(isSelected ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: IaraRadius.lg)
                    .strokeBorder(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.gray.opacity(0.2), lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: .black.opacity(0.06), radius: 8)
        }
        .buttonStyle(.plain)
    }
}
