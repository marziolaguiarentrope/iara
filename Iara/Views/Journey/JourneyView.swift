import SwiftUI
import SwiftData

struct JourneyView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @Query private var profiles: [UserProfile]
    @State private var showTTC = false
    @State private var showPregnancy = false

    private var profile: UserProfile? { profiles.first }
    private var userGoal: UserGoal { profile?.userGoal ?? .trackCycle }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Mode switcher
                    JourneyModePicker(activeGoal: userGoal)
                        .padding(.horizontal, IaraSpacing.md)

                    // Content based on goal
                    switch userGoal {
                    case .getPregnant:
                        TTCView()

                    case .pregnant:
                        PregnancyWeekView(profile: profile)

                    default:
                        JourneyDefaultView(
                            onTryTTC: { showTTC = true },
                            onTryPregnancy: { showPregnancy = true }
                        )
                    }

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(.top, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Jornada")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Mode Picker

struct JourneyModePicker: View {
    let activeGoal: UserGoal

    var body: some View {
        HStack(spacing: IaraSpacing.sm) {
            JourneyModeChip(icon: "heart.circle.fill", label: "TTC", isActive: activeGoal == .getPregnant, color: Color(red: 0.88, green: 0.36, blue: 0.48))
            JourneyModeChip(icon: "figure.maternity", label: "Gravidez", isActive: activeGoal == .pregnant, color: Color(red: 0.61, green: 0.44, blue: 0.83))
            JourneyModeChip(icon: "waveform.path.ecg", label: "Saúde", isActive: activeGoal == .trackHealth, color: Color(red: 0.32, green: 0.79, blue: 0.55))
        }
    }
}

struct JourneyModeChip: View {
    let icon: String
    let label: String
    let isActive: Bool
    let color: Color

    var body: some View {
        HStack(spacing: IaraSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 14))
            Text(label)
                .font(IaraFont.caption(13))
                .fontWeight(.semibold)
        }
        .foregroundColor(isActive ? .white : color)
        .padding(.horizontal, IaraSpacing.md)
        .padding(.vertical, IaraSpacing.sm)
        .background(isActive ? color : color.opacity(0.12))
        .clipShape(Capsule())
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Default (no specific journey)

struct JourneyDefaultView: View {
    let onTryTTC: () -> Void
    let onTryPregnancy: () -> Void

    var body: some View {
        VStack(spacing: IaraSpacing.md) {
            JourneyCard(
                emoji: "🥚",
                title: "Tentando Engravidar",
                subtitle: "Modo TTC com notificações de pico fértil, integração de testes de ovulação e checklist pré-concepcional.",
                color: Color(red: 0.88, green: 0.36, blue: 0.48),
                isPremium: true,
                action: onTryTTC
            )

            JourneyCard(
                emoji: "🤰",
                title: "Modo Gravidez",
                subtitle: "Acompanhe seu bebê semana a semana com desenvolvimento em linguagem afetiva, diário gestacional e checklist de pré-natal.",
                color: Color(red: 0.61, green: 0.44, blue: 0.83),
                isPremium: true,
                action: onTryPregnancy
            )
        }
        .padding(.horizontal, IaraSpacing.md)
    }
}

struct JourneyCard: View {
    let emoji: String
    let title: String
    let subtitle: String
    let color: Color
    let isPremium: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: IaraSpacing.md) {
                HStack {
                    Text(emoji)
                        .font(.system(size: 36))

                    Spacer()

                    if isPremium { PremiumBadge() }
                }

                Text(title)
                    .font(IaraFont.title(20))
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(IaraFont.body(14))
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.leading)

                HStack {
                    Text("Ativar modo")
                        .font(IaraFont.headline(14))
                        .foregroundColor(.white)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .padding(IaraSpacing.lg)
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.7)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.xl))
            .shadow(color: color.opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }
}
