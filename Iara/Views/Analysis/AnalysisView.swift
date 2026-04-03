import SwiftUI
import SwiftData

struct AnalysisView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query private var profiles: [UserProfile]
    @State private var showBasalChart = false
    @State private var showPCOSMode = false

    private var profile: UserProfile? { profiles.first }
    private var hasPCOS: Bool {
        profile?.healthConditions.contains(HealthCondition.pcos.rawValue) == true
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Cycle Stats Summary
                    CycleStatsSummaryCard(logs: logs, profile: profile)
                        .padding(.horizontal, IaraSpacing.md)

                    // PCOS mode banner
                    if hasPCOS {
                        PCOSModeBanner { showPCOSMode = true }
                            .padding(.horizontal, IaraSpacing.md)
                    }

                    // BBT Chart
                    NavigationLink(destination: BasalTemperatureChartView(logs: logs)) {
                        AnalysisFeatureCard(
                            icon: "thermometer.medium",
                            title: "Temperatura Basal",
                            subtitle: "Gráfico de TBC + confirmação de ovulação",
                            isPremium: true,
                            gradient: LinearGradient(
                                colors: [Color(red: 0.61, green: 0.44, blue: 0.83), Color(red: 0.42, green: 0.72, blue: 0.96)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, IaraSpacing.md)
                    .simultaneousGesture(TapGesture().onEnded {
                        if appViewModel.requiresPremium(for: .basalTemperatureChart) {
                            appViewModel.showPaywall = true
                        }
                    })

                    // Symptom Patterns
                    SymptomPatternsCard(logs: Array(logs.prefix(90)))
                        .padding(.horizontal, IaraSpacing.md)

                    // Mood Patterns
                    MoodPatternsCard(logs: Array(logs.prefix(90)))
                        .padding(.horizontal, IaraSpacing.md)

                    // Cycle History
                    CycleHistoryCard(logs: logs, profile: profile)
                        .padding(.horizontal, IaraSpacing.md)

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(.top, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Análise")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showPCOSMode) {
            PCOSModeView()
        }
    }
}

// MARK: - Cycle Stats Summary

struct CycleStatsSummaryCard: View {
    let logs: [DailyLog]
    let profile: UserProfile?

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Seu ciclo em números")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            HStack(spacing: IaraSpacing.md) {
                StatItem(
                    value: "\(profile?.averageCycleLength ?? 28)",
                    unit: "dias",
                    label: "Ciclo médio",
                    color: Color(red: 0.91, green: 0.33, blue: 0.48)
                )

                Divider().frame(height: 50)

                StatItem(
                    value: "\(profile?.averagePeriodDuration ?? 5)",
                    unit: "dias",
                    label: "Menstruação",
                    color: Color(red: 0.88, green: 0.36, blue: 0.48)
                )

                Divider().frame(height: 50)

                StatItem(
                    value: "\(logsThisMonth)",
                    unit: "registros",
                    label: "Este mês",
                    color: Color(red: 0.61, green: 0.44, blue: 0.83)
                )
            }
        }
        .iaraCard()
    }

    private var logsThisMonth: Int {
        let startOfMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: Date())) ?? Date()
        return logs.filter { $0.date >= startOfMonth }.count
    }
}

struct StatItem: View {
    let value: String
    let unit: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                Text(unit)
                    .font(IaraFont.caption(11))
                    .foregroundColor(.secondary)
            }
            Text(label)
                .font(IaraFont.caption(11))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - PCOS Banner

struct PCOSModeBanner: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: IaraSpacing.md) {
                Text("🔬")
                    .font(.system(size: 28))

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("Modo SOP Ativo")
                            .font(IaraFont.headline(15))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        PremiumBadge()
                    }
                    Text("Algoritmo adaptativo para ciclos irregulares")
                        .font(IaraFont.body(13))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding(IaraSpacing.md)
            .background(Color(red: 0.87, green: 0.77, blue: 0.97).opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: IaraRadius.lg)
                    .strokeBorder(Color(red: 0.61, green: 0.44, blue: 0.83).opacity(0.4), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Analysis Feature Card

struct AnalysisFeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let isPremium: Bool
    let gradient: LinearGradient

    var body: some View {
        HStack(spacing: IaraSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: IaraRadius.md)
                    .fill(gradient)
                    .frame(width: 52, height: 52)

                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: IaraSpacing.sm) {
                    Text(title)
                        .font(IaraFont.headline(15))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                    if isPremium { PremiumBadge() }
                }
                Text(subtitle)
                    .font(IaraFont.body(13))
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .iaraCard()
    }
}

// MARK: - Symptom Patterns

struct SymptomPatternsCard: View {
    let logs: [DailyLog]

    private var topSymptoms: [(SymptomType, Int)] {
        var counts: [SymptomType: Int] = [:]
        for log in logs {
            for symptomRaw in log.symptoms {
                if let symptom = SymptomType(rawValue: symptomRaw) {
                    counts[symptom, default: 0] += 1
                }
            }
        }
        return counts.sorted { $0.value > $1.value }.prefix(5).map { ($0.key, $0.value) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Sintomas mais frequentes")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            if topSymptoms.isEmpty {
                Text("Registre seus sintomas diariamente para ver padrões aqui.")
                    .font(IaraFont.body(14))
                    .foregroundColor(.secondary)
            } else {
                ForEach(topSymptoms, id: \.0) { symptom, count in
                    SymptomBar(symptom: symptom, count: count, maxCount: topSymptoms.first?.1 ?? 1)
                }
            }
        }
        .iaraCard()
    }
}

struct SymptomBar: View {
    let symptom: SymptomType
    let count: Int
    let maxCount: Int

    var body: some View {
        HStack(spacing: IaraSpacing.sm) {
            Image(systemName: symptom.icon)
                .font(.system(size: 13))
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                .frame(width: 20)

            Text(symptom.displayName)
                .font(IaraFont.body(13))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                .frame(width: 120, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.91, green: 0.33, blue: 0.48))
                        .frame(width: geo.size.width * CGFloat(count) / CGFloat(maxCount), height: 8)
                }
            }
            .frame(height: 8)

            Text("\(count)x")
                .font(IaraFont.caption(11))
                .foregroundColor(.secondary)
                .frame(width: 30, alignment: .trailing)
        }
    }
}

// MARK: - Mood Patterns

struct MoodPatternsCard: View {
    let logs: [DailyLog]

    private var moodCounts: [(MoodType, Int)] {
        var counts: [MoodType: Int] = [:]
        for log in logs {
            for moodRaw in log.moods {
                if let mood = MoodType(rawValue: moodRaw) {
                    counts[mood, default: 0] += 1
                }
            }
        }
        return counts.sorted { $0.value > $1.value }.prefix(6).map { ($0.key, $0.value) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Humores mais registrados")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            if moodCounts.isEmpty {
                Text("Registre seu humor diariamente para ver padrões aqui.")
                    .font(IaraFont.body(14))
                    .foregroundColor(.secondary)
            } else {
                let columns = Array(repeating: GridItem(.flexible()), count: 3)
                LazyVGrid(columns: columns, spacing: IaraSpacing.sm) {
                    ForEach(moodCounts, id: \.0) { mood, count in
                        VStack(spacing: 4) {
                            Text(mood.emoji)
                                .font(.system(size: 28))
                            Text(mood.displayName)
                                .font(IaraFont.caption(10))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            Text("\(count)x")
                                .font(IaraFont.caption(11))
                                .fontWeight(.semibold)
                                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(IaraSpacing.sm)
                        .background(Color.gray.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
                    }
                }
            }
        }
        .iaraCard()
    }
}

// MARK: - Cycle History

struct CycleHistoryCard: View {
    let logs: [DailyLog]
    let profile: UserProfile?

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack {
                Text("Histórico de ciclos")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                Spacer()

                IaraTag(text: "3 meses", color: Color(red: 0.91, green: 0.33, blue: 0.48))
            }

            let menstruationDates = logs.filter { $0.hasMenstruation }.sorted { $0.date > $1.date }

            if menstruationDates.isEmpty {
                Text("Registre o início de suas menstruações para ver o histórico.")
                    .font(IaraFont.body(14))
                    .foregroundColor(.secondary)
            } else {
                ForEach(menstruationDates.prefix(6)) { log in
                    HStack {
                        Circle()
                            .fill(Color(red: 0.88, green: 0.36, blue: 0.48))
                            .frame(width: 8, height: 8)

                        Text(log.date.longDateString)
                            .font(IaraFont.body(14))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        Spacer()

                        if let flow = log.flowLevel {
                            IaraTag(text: flow.displayName, color: Color(red: 0.88, green: 0.36, blue: 0.48))
                        }
                    }
                }
            }
        }
        .iaraCard()
    }
}
