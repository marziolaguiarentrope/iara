import SwiftUI
import SwiftData

struct HomeView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @StateObject private var cycleViewModel = CycleViewModel()
    @Query private var logs: [DailyLog]
    @Query private var profiles: [UserProfile]
    @State private var showDailyLog = false
    @State private var selectedDayLog: DailyLog?

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Header greeting
                    HomeHeaderView(
                        appViewModel: appViewModel,
                        profile: profile,
                        onLogTap: { showDailyLog = true }
                    )

                    // Phase card
                    if let prediction = appViewModel.cyclePrediction {
                        CyclePhaseCard(prediction: prediction)
                            .padding(.horizontal, IaraSpacing.md)
                    }

                    // Calendar
                    CycleCalendarView(
                        cycleViewModel: cycleViewModel,
                        logs: logs,
                        prediction: appViewModel.cyclePrediction,
                        onDaySelected: { day in
                            cycleViewModel.selectedDate = day.date
                            let log = logs.first {
                                Calendar.current.isDate($0.date, inSameDayAs: day.date)
                            }
                            selectedDayLog = log
                            showDailyLog = true
                        }
                    )
                    .padding(.horizontal, IaraSpacing.md)

                    // Today's quick log
                    QuickLogCard(onTap: { showDailyLog = true })
                        .padding(.horizontal, IaraSpacing.md)

                    // Upcoming events
                    if let prediction = appViewModel.cyclePrediction {
                        UpcomingEventsCard(prediction: prediction)
                            .padding(.horizontal, IaraSpacing.md)
                    }

                    Spacer(minLength: IaraSpacing.xl)
                }
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showDailyLog = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                    }
                }
            }
        }
        .sheet(isPresented: $showDailyLog) {
            DailyLogView(date: cycleViewModel.selectedDate)
        }
        .onAppear {
            if let profile {
                appViewModel.refreshPrediction(logs: logs, profile: profile)
                cycleViewModel.generateCalendar(logs: logs, prediction: appViewModel.cyclePrediction)
            }
        }
        .onChange(of: logs.count) { _, _ in
            if let profile {
                appViewModel.refreshPrediction(logs: logs, profile: profile)
                cycleViewModel.generateCalendar(logs: logs, prediction: appViewModel.cyclePrediction)
            }
        }
    }
}

// MARK: - Home Header

struct HomeHeaderView: View {
    let appViewModel: AppViewModel
    let profile: UserProfile?
    let onLogTap: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(appViewModel.greetingMessage)\(profile?.name.isEmpty == false ? ", \(profile!.name.components(separatedBy: " ").first ?? "")!" : "!")")
                    .font(IaraFont.title(20))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                Text(appViewModel.cycleStatusMessage)
                    .font(IaraFont.body())
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Profile avatar
            ZStack {
                Circle()
                    .fill(LinearGradient.iaraGradient)
                    .frame(width: 44, height: 44)

                Text(profile?.name.prefix(1).uppercased() ?? "I")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, IaraSpacing.md)
        .padding(.top, IaraSpacing.md)
    }
}

// MARK: - Phase Card

struct CyclePhaseCard: View {
    let prediction: CyclePrediction

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(phaseColor)
                            .frame(width: 10, height: 10)

                        Text(prediction.currentPhase.displayName.uppercased())
                            .font(IaraFont.caption(11))
                            .fontWeight(.semibold)
                            .foregroundColor(phaseColor)
                            .tracking(1)
                    }

                    Text("Dia \(prediction.currentCycleDay) do ciclo")
                        .font(IaraFont.title(22))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                }

                Spacer()

                // Confidence meter
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(prediction.confidenceLevel * 100))%")
                        .font(IaraFont.headline(17))
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))

                    Text("precisão")
                        .font(IaraFont.caption(11))
                        .foregroundColor(.secondary)
                }
            }

            Text(prediction.currentPhase.description)
                .font(IaraFont.body(14))
                .foregroundColor(.secondary)
                .lineLimit(3)

            // Next period countdown
            HStack(spacing: IaraSpacing.lg) {
                PredictionPill(
                    icon: "drop.fill",
                    label: "Menstruação",
                    value: daysUntilPeriod,
                    color: Color(red: 0.88, green: 0.36, blue: 0.48)
                )

                if prediction.isInFertileWindow {
                    PredictionPill(
                        icon: "egg.fill",
                        label: "Fértil agora",
                        value: "🥚 Ativa",
                        color: Color(red: 0.32, green: 0.79, blue: 0.55)
                    )
                } else {
                    PredictionPill(
                        icon: "leaf.fill",
                        label: "Janela fértil",
                        value: daysUntilFertile,
                        color: Color(red: 0.32, green: 0.79, blue: 0.55)
                    )
                }
            }
        }
        .iaraCard()
    }

    private var phaseColor: Color {
        switch prediction.currentPhase {
        case .menstruation: return Color(red: 0.88, green: 0.36, blue: 0.48)
        case .follicular: return Color(red: 0.42, green: 0.72, blue: 0.96)
        case .ovulation: return Color(red: 0.20, green: 0.70, blue: 0.40)
        case .luteal: return Color(red: 0.75, green: 0.56, blue: 0.96)
        }
    }

    private var daysUntilPeriod: String {
        let days = Date().daysBetween(prediction.nextPeriodDate)
        if days <= 0 { return "Hoje/Amanhã" }
        return "em \(days) dias"
    }

    private var daysUntilFertile: String {
        let days = Date().daysBetween(prediction.fertileWindowStart)
        if days <= 0 { return "Passou" }
        return "em \(days) dias"
    }
}

struct PredictionPill: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: IaraSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)

            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(IaraFont.caption(11))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(IaraFont.caption(13))
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }
        }
        .padding(.horizontal, IaraSpacing.sm)
        .padding(.vertical, IaraSpacing.xs)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
    }
}

// MARK: - Quick Log Card

struct QuickLogCard: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: IaraSpacing.md) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.iaraGradient)
                        .frame(width: 48, height: 48)

                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Registrar meu dia")
                        .font(IaraFont.headline())
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                    Text("Sintomas, humor, fluxo e mais")
                        .font(IaraFont.body(14))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(.plain)
        .iaraCard()
    }
}

// MARK: - Upcoming Events

struct UpcomingEventsCard: View {
    let prediction: CyclePrediction

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Próximos eventos")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            VStack(spacing: IaraSpacing.sm) {
                EventRow(
                    icon: "🥚",
                    title: "Janela Fértil",
                    date: "\(prediction.fertileWindowStart.shortDateString) – \(prediction.fertileWindowEnd.shortDateString)",
                    color: Color(red: 0.32, green: 0.79, blue: 0.55)
                )

                EventRow(
                    icon: "✨",
                    title: "Pico de Ovulação",
                    date: prediction.estimatedOvulationDate.shortDateString,
                    color: Color(red: 0.20, green: 0.70, blue: 0.40)
                )

                EventRow(
                    icon: "💗",
                    title: "Próxima Menstruação",
                    date: prediction.nextPeriodDate.shortDateString,
                    color: Color(red: 0.88, green: 0.36, blue: 0.48)
                )
            }
        }
        .iaraCard()
    }
}

struct EventRow: View {
    let icon: String
    let title: String
    let date: String
    let color: Color

    var body: some View {
        HStack {
            Text(icon)
                .font(.system(size: 20))

            Text(title)
                .font(IaraFont.body())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            Spacer()

            Text(date)
                .font(IaraFont.caption(13))
                .fontWeight(.medium)
                .foregroundColor(color)
        }
        .padding(.vertical, IaraSpacing.xs)
    }
}
