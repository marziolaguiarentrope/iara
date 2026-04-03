import SwiftUI
import SwiftData

struct TTCView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @State private var showOvulationTest = false

    var body: some View {
        VStack(spacing: IaraSpacing.lg) {

            // Fertile window status
            if let prediction = appViewModel.cyclePrediction {
                TTCFertileStatusCard(prediction: prediction)
                    .padding(.horizontal, IaraSpacing.md)
            }

            // Today's TTC checklist
            TTCDailyChecklistCard(
                logs: logs,
                onOvulationTest: { showOvulationTest = true }
            )
            .padding(.horizontal, IaraSpacing.md)

            // Pre-conception checklist
            TTCPreConceptionCard()
                .padding(.horizontal, IaraSpacing.md)

            // Trying duration tracker
            TTCTryingDurationCard()
                .padding(.horizontal, IaraSpacing.md)
        }
        .sheet(isPresented: $showOvulationTest) {
            OvulationTestView()
        }
    }
}

// MARK: - Fertile Status Card

struct TTCFertileStatusCard: View {
    let prediction: CyclePrediction

    var body: some View {
        VStack(spacing: IaraSpacing.md) {
            // Status indicator
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(fertileStatusTitle)
                        .font(IaraFont.title(22))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                    Text(fertileStatusSubtitle)
                        .font(IaraFont.body(14))
                        .foregroundColor(.secondary)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(fertileStatusColor.opacity(0.15))
                        .frame(width: 64, height: 64)

                    Text(fertileStatusEmoji)
                        .font(.system(size: 32))
                }
            }

            // Fertile window timeline
            FertileWindowTimeline(prediction: prediction)
        }
        .iaraCard()
    }

    private var fertileStatusTitle: String {
        if prediction.isInFertileWindow { return "🥚 Você está fértil!" }
        let days = Date().daysBetween(prediction.fertileWindowStart)
        if days <= 0 { return "Janela fértil passou" }
        return "Janela fértil em \(days) dia\(days == 1 ? "" : "s")"
    }

    private var fertileStatusSubtitle: String {
        if prediction.isInFertileWindow {
            return "Este é o melhor momento para tentar! 💫"
        }
        return "Ovulação prevista para \(prediction.estimatedOvulationDate.shortDateString)"
    }

    private var fertileStatusColor: Color {
        prediction.isInFertileWindow ? Color(red: 0.32, green: 0.79, blue: 0.55) : Color(red: 0.91, green: 0.33, blue: 0.48)
    }

    private var fertileStatusEmoji: String {
        prediction.isInFertileWindow ? "🌟" : "⏳"
    }
}

// MARK: - Fertile Window Timeline

struct FertileWindowTimeline: View {
    let prediction: CyclePrediction

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            Text("JANELA FÉRTIL")
                .font(IaraFont.caption(10))
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .tracking(1)

            HStack(spacing: 0) {
                ForEach(-2...3, id: \.self) { offset in
                    let date = prediction.estimatedOvulationDate.adding(days: offset)
                    let isOvulation = offset == 0
                    let isFertile = offset >= -5 && offset <= 1
                    let isToday = date.isToday

                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(isOvulation ? Color(red: 0.20, green: 0.70, blue: 0.40) : (isFertile ? Color(red: 0.32, green: 0.79, blue: 0.55).opacity(0.5) : Color.gray.opacity(0.1)))
                                .frame(width: isOvulation ? 40 : 32, height: isOvulation ? 40 : 32)

                            if isToday {
                                Circle()
                                    .strokeBorder(Color(red: 0.91, green: 0.33, blue: 0.48), lineWidth: 2.5)
                                    .frame(width: isOvulation ? 44 : 36, height: isOvulation ? 44 : 36)
                            }

                            Text(isOvulation ? "🥚" : "\(date.dayOfMonth)")
                                .font(isOvulation ? .system(size: 18) : IaraFont.body(12))
                                .foregroundColor(isFertile ? .white : Color(red: 0.10, green: 0.10, blue: 0.18))
                        }

                        Text(dayLabel(offset: offset))
                            .font(IaraFont.caption(9))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func dayLabel(offset: Int) -> String {
        switch offset {
        case -2: return "D-2"
        case -1: return "D-1"
        case 0: return "Ovu\nlação"
        case 1: return "D+1"
        case 2: return "D+2"
        case 3: return "D+3"
        default: return ""
        }
    }
}

// MARK: - Daily Checklist

struct TTCDailyChecklistCard: View {
    let logs: [DailyLog]
    let onOvulationTest: () -> Void

    private var todayLog: DailyLog? {
        logs.first { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Checklist de hoje")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            VStack(spacing: IaraSpacing.sm) {
                ChecklistItem(
                    isCompleted: todayLog?.basalTemperature != nil,
                    icon: "thermometer.medium",
                    title: "Temperatura basal",
                    subtitle: todayLog?.basalTemperature.map { String(format: "%.2f°C", $0) } ?? "Não registrada"
                )

                ChecklistItem(
                    isCompleted: todayLog?.cervicalMucus != nil,
                    icon: "drop.halffull",
                    title: "Muco cervical",
                    subtitle: todayLog?.cervicalMucus.flatMap { CervicalMucusType(rawValue: $0) }?.displayName ?? "Não observado"
                )

                Button(action: onOvulationTest) {
                    ChecklistItem(
                        isCompleted: todayLog?.ovulationTestResult != nil,
                        icon: "testtube.2",
                        title: "Teste de ovulação",
                        subtitle: todayLog?.ovulationTestResult.flatMap { OvulationTestResult(rawValue: $0) }?.displayName ?? "Tocar para registrar"
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .iaraCard()
    }
}

struct ChecklistItem: View {
    let isCompleted: Bool
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: IaraSpacing.md) {
            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 22))
                .foregroundColor(isCompleted ? Color(red: 0.32, green: 0.79, blue: 0.55) : .gray.opacity(0.4))

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: IaraSpacing.sm) {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(title)
                        .font(IaraFont.body(14))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                }
                Text(subtitle)
                    .font(IaraFont.caption(12))
                    .foregroundColor(isCompleted ? Color(red: 0.32, green: 0.79, blue: 0.55) : .secondary)
            }

            Spacer()

            if !isCompleted {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(IaraSpacing.sm)
        .background(isCompleted ? Color(red: 0.32, green: 0.79, blue: 0.55).opacity(0.07) : Color.gray.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
    }
}

// MARK: - Pre-conception checklist

struct TTCPreConceptionCard: View {
    @State private var checkedItems: Set<Int> = []

    private let items = [
        "Ácido fólico 400mcg/dia (iniciar 3 meses antes)",
        "Consulta ginecológica pré-concepcional",
        "Exames de sangue: tieoide, rubéola, toxoplasmose, sífilis",
        "Vacinas em dia (rubéola, hepatite B)",
        "Parar de fumar e consumo de álcool",
        "Manter peso saudável",
        "Parceiro: espermograma e consulta urológica"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack {
                Text("Checklist pré-concepcional")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                Spacer()

                Text("\(checkedItems.count)/\(items.count)")
                    .font(IaraFont.caption(12))
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
            }

            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Button {
                    IaraHaptic.light()
                    if checkedItems.contains(index) { checkedItems.remove(index) } else { checkedItems.insert(index) }
                } label: {
                    HStack(spacing: IaraSpacing.sm) {
                        Image(systemName: checkedItems.contains(index) ? "checkmark.square.fill" : "square")
                            .font(.system(size: 18))
                            .foregroundColor(checkedItems.contains(index) ? Color(red: 0.32, green: 0.79, blue: 0.55) : .gray.opacity(0.5))

                        Text(item)
                            .font(IaraFont.body(13))
                            .foregroundColor(checkedItems.contains(index) ? .secondary : Color(red: 0.10, green: 0.10, blue: 0.18))
                            .strikethrough(checkedItems.contains(index))
                            .multilineTextAlignment(.leading)

                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .iaraCard()
    }
}

// MARK: - Trying Duration Tracker

struct TTCTryingDurationCard: View {
    @AppStorage("ttcStartDate") private var ttcStartDateString: String = ""

    private var ttcStartDate: Date? {
        guard !ttcStartDateString.isEmpty,
              let interval = Double(ttcStartDateString)
        else { return nil }
        return Date(timeIntervalSince1970: interval)
    }

    private var monthsTrying: Int? {
        guard let start = ttcStartDate else { return nil }
        return Calendar.current.dateComponents([.month], from: start, to: Date()).month
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            Text("Há quanto tempo estou tentando")
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            if let months = monthsTrying {
                HStack {
                    Text("\(months)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(LinearGradient.iaraGradient)

                    VStack(alignment: .leading) {
                        Text("mese\(months == 1 ? "" : "s")")
                            .font(IaraFont.title())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        Text(since: ttcStartDate ?? Date())
                    }
                }

                if months >= 12 {
                    HStack(spacing: IaraSpacing.sm) {
                        Image(systemName: "heart.circle.fill")
                            .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        Text("Pode ser a hora de conversar com um especialista em reprodução. Você não está sozinha. 💗")
                            .font(IaraFont.body(13))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                    }
                    .padding(IaraSpacing.sm)
                    .background(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                    .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
                }
            } else {
                Button {
                    ttcStartDateString = String(Date().timeIntervalSince1970)
                } label: {
                    Text("Começar a contar agora")
                        .font(IaraFont.body())
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                }
            }
        }
        .iaraCard()
    }
}

private extension Text {
    init(since date: Date) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateStyle = .medium
        self.init("desde \(formatter.string(from: date))")
    }
}
