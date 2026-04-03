import SwiftUI
import SwiftData

struct OnboardingView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @StateObject private var viewModel = OnboardingViewModel()
    @Environment(\.modelContext) private var context

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.99, green: 0.96, blue: 0.97),
                    Color(red: 0.95, green: 0.90, blue: 0.99)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress bar
                if viewModel.currentStep > 0 {
                    OnboardingProgressBar(progress: viewModel.progress)
                        .padding(.horizontal, IaraSpacing.lg)
                        .padding(.top, IaraSpacing.md)
                }

                // Step content
                TabView(selection: $viewModel.currentStep) {
                    OnboardingWelcomeStep()
                        .tag(0)

                    OnboardingGoalStep(viewModel: viewModel)
                        .tag(1)

                    OnboardingNameStep(viewModel: viewModel)
                        .tag(2)

                    OnboardingLastPeriodStep(viewModel: viewModel)
                        .tag(3)

                    OnboardingCycleLengthStep(viewModel: viewModel)
                        .tag(4)

                    OnboardingPeriodDurationStep(viewModel: viewModel)
                        .tag(5)

                    OnboardingHealthConditionStep(viewModel: viewModel)
                        .tag(6)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: viewModel.currentStep)

                // Navigation buttons
                OnboardingNavigationButtons(viewModel: viewModel) {
                    finishOnboarding()
                }
                .padding(.horizontal, IaraSpacing.lg)
                .padding(.bottom, IaraSpacing.xl)
            }
        }
    }

    private func finishOnboarding() {
        let profile = viewModel.buildUserProfile()
        context.insert(profile)

        if viewModel.notificationsEnabled {
            Task {
                await NotificationService.shared.requestAuthorization()
                NotificationService.shared.scheduleDailyLogReminder()
            }
        }

        try? context.save()
        appViewModel.completeOnboarding()
    }
}

// MARK: - Progress Bar

struct OnboardingProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.91, green: 0.33, blue: 0.48).opacity(0.15))
                    .frame(height: 4)

                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient.iaraGradient)
                    .frame(width: geometry.size.width * progress, height: 4)
                    .animation(.easeInOut(duration: 0.4), value: progress)
            }
        }
        .frame(height: 4)
    }
}

// MARK: - Navigation Buttons

struct OnboardingNavigationButtons: View {
    @ObservedObject var viewModel: OnboardingViewModel
    let onComplete: () -> Void

    private var isLastStep: Bool { viewModel.currentStep == viewModel.totalSteps - 1 }

    var body: some View {
        VStack(spacing: IaraSpacing.sm) {
            IaraPrimaryButton(
                title: isLastStep ? "Começar minha jornada ✨" : "Continuar",
                action: {
                    IaraHaptic.light()
                    if isLastStep {
                        onComplete()
                    } else {
                        viewModel.advance()
                    }
                },
                isDisabled: !viewModel.canAdvance
            )

            if viewModel.currentStep > 0 {
                Button("Voltar") {
                    IaraHaptic.light()
                    viewModel.back()
                }
                .font(IaraFont.body())
                .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Step 0: Welcome

struct OnboardingWelcomeStep: View {
    var body: some View {
        VStack(spacing: IaraSpacing.xl) {
            Spacer()

            // Logo/illustration area
            ZStack {
                Circle()
                    .fill(LinearGradient.iaraGradient)
                    .frame(width: 140, height: 140)
                    .shadow(color: Color(red: 0.91, green: 0.33, blue: 0.48).opacity(0.4), radius: 30)

                Text("🌸")
                    .font(.system(size: 64))
            }

            VStack(spacing: IaraSpacing.md) {
                Text("Iara")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.iaraGradient)

                Text("Seu ciclo. Seu corpo.\nSua jornada.")
                    .font(IaraFont.title(22))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                Text("O primeiro app de saúde reprodutiva\nfeito para mulheres brasileiras. 💗")
                    .font(IaraFont.body())
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            // Feature pills
            VStack(spacing: IaraSpacing.sm) {
                OnboardingFeaturePill(icon: "calendar.circle.fill", text: "Rastreamento inteligente do ciclo")
                OnboardingFeaturePill(icon: "waveform.path.ecg", text: "Previsões adaptadas ao seu corpo")
                OnboardingFeaturePill(icon: "heart.circle.fill", text: "Suporte de TTC até a gestação")
                OnboardingFeaturePill(icon: "cross.circle.fill", text: "Guia 'Como pedir pelo SUS'")
            }
            .padding(.horizontal, IaraSpacing.lg)

            Spacer()
        }
        .padding(.horizontal, IaraSpacing.lg)
    }
}

struct OnboardingFeaturePill: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: IaraSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                .frame(width: 32)

            Text(text)
                .font(IaraFont.body())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            Spacer()
        }
        .padding(IaraSpacing.md)
        .background(Color.white.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
    }
}

// MARK: - Step 1: Goal

struct OnboardingGoalStep: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: IaraSpacing.lg) {
                OnboardingStepHeader(
                    title: viewModel.stepTitle,
                    subtitle: viewModel.stepSubtitle
                )

                VStack(spacing: IaraSpacing.sm) {
                    ForEach(UserGoal.allCases, id: \.self) { goal in
                        GoalSelectionCard(
                            goal: goal,
                            isSelected: viewModel.selectedGoal == goal,
                            action: {
                                IaraHaptic.light()
                                viewModel.selectedGoal = goal
                            }
                        )
                    }
                }
                .padding(.horizontal, IaraSpacing.lg)
            }
            .padding(.top, IaraSpacing.xl)
        }
    }
}

struct GoalSelectionCard: View {
    let goal: UserGoal
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: IaraSpacing.md) {
                ZStack {
                    Circle()
                        .fill(isSelected ? LinearGradient.iaraGradient : LinearGradient(colors: [Color.gray.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 44, height: 44)

                    Image(systemName: goal.icon)
                        .font(.system(size: 20))
                        .foregroundColor(isSelected ? .white : .gray)
                }

                Text(goal.displayName)
                    .font(IaraFont.headline())
                    .foregroundColor(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18))

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                }
            }
            .padding(IaraSpacing.md)
            .background(isSelected ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: IaraRadius.lg)
                    .strokeBorder(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Step 2: Name

struct OnboardingNameStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: IaraSpacing.xl) {
            OnboardingStepHeader(title: viewModel.stepTitle, subtitle: viewModel.stepSubtitle)

            Text("🌸")
                .font(.system(size: 72))

            TextField("Seu nome", text: $viewModel.name)
                .font(IaraFont.title(26))
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .padding(IaraSpacing.md)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
                .shadow(color: .black.opacity(0.07), radius: 12)
                .padding(.horizontal, IaraSpacing.xl)
                .submitLabel(.done)
                .onSubmit { hideKeyboard() }

            Spacer()
        }
        .padding(.top, IaraSpacing.xl)
        .padding(.horizontal, IaraSpacing.lg)
        .onAppear { isFocused = true }
    }
}

// MARK: - Step 3: Last Period

struct OnboardingLastPeriodStep: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: IaraSpacing.xl) {
            OnboardingStepHeader(title: viewModel.stepTitle, subtitle: viewModel.stepSubtitle)

            Text("📅")
                .font(.system(size: 64))

            DatePicker(
                "",
                selection: $viewModel.lastPeriodDate,
                in: Date().adding(days: -90)...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(Color(red: 0.91, green: 0.33, blue: 0.48))
            .padding(.horizontal, IaraSpacing.md)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .shadow(color: .black.opacity(0.06), radius: 10)
            .padding(.horizontal, IaraSpacing.lg)
            .environment(\.locale, Locale(identifier: "pt_BR"))

            Spacer()
        }
        .padding(.top, IaraSpacing.xl)
    }
}

// MARK: - Step 4: Cycle Length

struct OnboardingCycleLengthStep: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: IaraSpacing.xl) {
            OnboardingStepHeader(title: viewModel.stepTitle, subtitle: viewModel.stepSubtitle)

            Text("🔄")
                .font(.system(size: 64))

            VStack(spacing: IaraSpacing.lg) {
                Text(viewModel.cycleLengthLabel)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.iaraGradient)

                Text(viewModel.cycleLengthDescription)
                    .font(IaraFont.body())
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .animation(.easeInOut, value: viewModel.cycleLength)

                Slider(value: Binding(
                    get: { Double(viewModel.cycleLength) },
                    set: { viewModel.cycleLength = Int($0) }
                ), in: 14...90, step: 1)
                .tint(Color(red: 0.91, green: 0.33, blue: 0.48))

                HStack {
                    Text("14 dias")
                    Spacer()
                    Text("90 dias")
                }
                .font(IaraFont.caption())
                .foregroundColor(.secondary)
            }
            .padding(IaraSpacing.xl)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .shadow(color: .black.opacity(0.06), radius: 10)
            .padding(.horizontal, IaraSpacing.lg)

            Spacer()
        }
        .padding(.top, IaraSpacing.xl)
    }
}

// MARK: - Step 5: Period Duration

struct OnboardingPeriodDurationStep: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: IaraSpacing.xl) {
            OnboardingStepHeader(title: viewModel.stepTitle, subtitle: viewModel.stepSubtitle)

            Text("🌊")
                .font(.system(size: 64))

            VStack(spacing: IaraSpacing.lg) {
                Text(viewModel.periodDurationLabel)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.iaraGradient)

                Slider(value: Binding(
                    get: { Double(viewModel.periodDuration) },
                    set: { viewModel.periodDuration = Int($0) }
                ), in: 1...10, step: 1)
                .tint(Color(red: 0.91, green: 0.33, blue: 0.48))

                HStack {
                    Text("1 dia")
                    Spacer()
                    Text("10 dias")
                }
                .font(IaraFont.caption())
                .foregroundColor(.secondary)
            }
            .padding(IaraSpacing.xl)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .shadow(color: .black.opacity(0.06), radius: 10)
            .padding(.horizontal, IaraSpacing.lg)

            Spacer()
        }
        .padding(.top, IaraSpacing.xl)
    }
}

// MARK: - Step 6: Health Conditions

struct OnboardingHealthConditionStep: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: IaraSpacing.lg) {
                OnboardingStepHeader(title: viewModel.stepTitle, subtitle: viewModel.stepSubtitle)

                VStack(spacing: IaraSpacing.sm) {
                    ForEach(HealthCondition.allCases, id: \.self) { condition in
                        HealthConditionCard(
                            condition: condition,
                            isSelected: viewModel.selectedConditions.contains(condition),
                            action: { viewModel.toggleCondition(condition) }
                        )
                    }
                }
                .padding(.horizontal, IaraSpacing.lg)

                Text("Você pode alterar isso a qualquer momento nas configurações.")
                    .font(IaraFont.caption())
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, IaraSpacing.xl)
            }
            .padding(.top, IaraSpacing.xl)
        }
    }
}

struct HealthConditionCard: View {
    let condition: HealthCondition
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            IaraHaptic.light()
            action()
        }) {
            HStack {
                Text(condition.displayName)
                    .font(IaraFont.body())
                    .foregroundColor(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18))
                    .multilineTextAlignment(.leading)

                Spacer()

                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                    .foregroundColor(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : .gray)
                    .font(.system(size: 22))
            }
            .padding(IaraSpacing.md)
            .background(isSelected ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: IaraRadius.lg)
                    .strokeBorder(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.05), radius: 8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Shared Header

struct OnboardingStepHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: IaraSpacing.sm) {
            Text(title)
                .font(IaraFont.display(28))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(IaraFont.body())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, IaraSpacing.lg)
    }
}
