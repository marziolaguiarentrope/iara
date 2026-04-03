import SwiftUI
import SwiftData

struct DailyLogView: View {

    let date: Date

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var logs: [DailyLog]

    @State private var selectedFlow: FlowIntensity?
    @State private var selectedMoods: Set<MoodType> = []
    @State private var selectedSymptoms: Set<SymptomType> = []
    @State private var selectedEnergy: EnergyLevel?
    @State private var selectedMucus: CervicalMucusType?
    @State private var basalTemperature: String = ""
    @State private var ovulationTestResult: OvulationTestResult?
    @State private var notes: String = ""
    @State private var libido: Int = 0
    @State private var isSaving: Bool = false

    private var existingLog: DailyLog? {
        logs.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Date header
                    DailyLogDateHeader(date: date)

                    // Flow intensity
                    LogSection(title: "Fluxo menstrual", icon: "drop.fill") {
                        FlowSelectionView(selected: $selectedFlow)
                    }

                    // Mood
                    LogSection(title: "Humor", icon: "face.smiling.fill") {
                        MoodSelectionView(selected: $selectedMoods)
                    }

                    // Symptoms
                    LogSection(title: "Sintomas", icon: "bolt.fill") {
                        SymptomSelectionView(selected: $selectedSymptoms)
                    }

                    // Energy
                    LogSection(title: "Energia", icon: "battery.75percent") {
                        EnergySelectionView(selected: $selectedEnergy)
                    }

                    // Cervical mucus
                    LogSection(title: "Muco cervical", icon: "drop.halffull") {
                        MucusSelectionView(selected: $selectedMucus)
                    }

                    // Basal temperature
                    LogSection(title: "Temperatura basal", icon: "thermometer.medium") {
                        BasalTemperatureInput(temperature: $basalTemperature)
                    }

                    // Ovulation test
                    LogSection(title: "Teste de ovulação (LH)", icon: "testtube.2") {
                        OvulationTestSelection(selected: $ovulationTestResult)
                    }

                    // Libido
                    LogSection(title: "Libido", icon: "heart.fill") {
                        LibidoSlider(value: $libido)
                    }

                    // Notes
                    LogSection(title: "Anotações", icon: "note.text") {
                        NotesInput(text: $notes)
                    }

                    Spacer(minLength: IaraSpacing.xxl)
                }
                .padding(.horizontal, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Registro do Dia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar") { dismiss() }
                        .foregroundColor(.secondary)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        saveLog()
                    } label: {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text("Salvar")
                                .fontWeight(.semibold)
                                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        }
                    }
                }
            }
        }
        .onAppear { loadExistingLog() }
    }

    // MARK: - Load & Save

    private func loadExistingLog() {
        guard let log = existingLog else { return }
        selectedFlow = log.flowLevel
        selectedMoods = Set(log.moods.compactMap { MoodType(rawValue: $0) })
        selectedSymptoms = Set(log.symptoms.compactMap { SymptomType(rawValue: $0) })
        selectedEnergy = log.energyLevel.flatMap { EnergyLevel(rawValue: $0) }
        selectedMucus = log.cervicalMucus.flatMap { CervicalMucusType(rawValue: $0) }
        if let temp = log.basalTemperature { basalTemperature = String(temp) }
        ovulationTestResult = log.ovulationTestResult.flatMap { OvulationTestResult(rawValue: $0) }
        notes = log.notes
        libido = log.libido
    }

    private func saveLog() {
        isSaving = true
        IaraHaptic.success()

        let log = existingLog ?? DailyLog(date: date.startOfDay)

        log.flowIntensity = selectedFlow?.rawValue
        log.moods = selectedMoods.map { $0.rawValue }
        log.symptoms = selectedSymptoms.map { $0.rawValue }
        log.energyLevel = selectedEnergy?.rawValue
        log.cervicalMucus = selectedMucus?.rawValue
        log.basalTemperature = Double(basalTemperature.replacingOccurrences(of: ",", with: "."))
        log.ovulationTestResult = ovulationTestResult?.rawValue
        log.notes = notes
        log.libido = libido
        log.updatedAt = Date()

        if existingLog == nil {
            context.insert(log)
        }

        try? context.save()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
}

// MARK: - Date Header

struct DailyLogDateHeader: View {
    let date: Date

    var body: some View {
        VStack(spacing: 4) {
            Text(date.isToday ? "Hoje" : date.longDateString)
                .font(IaraFont.title(20))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            if date.isToday {
                Text(date.longDateString)
                    .font(IaraFont.body(14))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, IaraSpacing.sm)
    }
}

// MARK: - Log Section

struct LogSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            HStack(spacing: IaraSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))

                Text(title)
                    .font(IaraFont.headline(15))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            content
        }
        .padding(IaraSpacing.md)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Flow Selection

struct FlowSelectionView: View {
    @Binding var selected: FlowIntensity?

    var body: some View {
        HStack(spacing: IaraSpacing.sm) {
            ForEach(FlowIntensity.allCases, id: \.self) { intensity in
                Button {
                    IaraHaptic.light()
                    selected = selected == intensity ? nil : intensity
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: flowIconSize(intensity)))
                            .foregroundColor(selected == intensity ? Color(red: 0.88, green: 0.36, blue: 0.48) : .gray.opacity(0.4))

                        Text(intensity.displayName)
                            .font(IaraFont.caption(9))
                            .foregroundColor(selected == intensity ? Color(red: 0.88, green: 0.36, blue: 0.48) : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, IaraSpacing.sm)
                    .background(selected == intensity ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.gray.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
                    .overlay(
                        RoundedRectangle(cornerRadius: IaraRadius.sm)
                            .strokeBorder(selected == intensity ? Color(red: 0.88, green: 0.36, blue: 0.48) : Color.clear, lineWidth: 1.5)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func flowIconSize(_ intensity: FlowIntensity) -> CGFloat {
        switch intensity {
        case .spotting: return 12
        case .light: return 16
        case .medium: return 20
        case .heavy: return 24
        case .veryHeavy: return 28
        }
    }
}

// MARK: - Mood Selection

struct MoodSelectionView: View {
    @Binding var selected: Set<MoodType>

    let columns = Array(repeating: GridItem(.flexible(), spacing: IaraSpacing.sm), count: 4)

    var body: some View {
        LazyVGrid(columns: columns, spacing: IaraSpacing.sm) {
            ForEach(MoodType.allCases, id: \.self) { mood in
                Button {
                    IaraHaptic.light()
                    if selected.contains(mood) {
                        selected.remove(mood)
                    } else {
                        selected.insert(mood)
                    }
                } label: {
                    VStack(spacing: 4) {
                        Text(mood.emoji)
                            .font(.system(size: 26))
                        Text(mood.displayName)
                            .font(IaraFont.caption(9))
                            .foregroundColor(selected.contains(mood) ? Color(red: 0.91, green: 0.33, blue: 0.48) : .secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, IaraSpacing.sm)
                    .background(selected.contains(mood) ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.gray.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
                    .overlay(
                        RoundedRectangle(cornerRadius: IaraRadius.sm)
                            .strokeBorder(selected.contains(mood) ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.clear, lineWidth: 1.5)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Symptom Selection

struct SymptomSelectionView: View {
    @Binding var selected: Set<SymptomType>

    let columns = Array(repeating: GridItem(.flexible(), spacing: IaraSpacing.sm), count: 2)

    var body: some View {
        LazyVGrid(columns: columns, spacing: IaraSpacing.sm) {
            ForEach(SymptomType.allCases, id: \.self) { symptom in
                Button {
                    IaraHaptic.light()
                    if selected.contains(symptom) { selected.remove(symptom) } else { selected.insert(symptom) }
                } label: {
                    HStack(spacing: IaraSpacing.sm) {
                        Image(systemName: symptom.icon)
                            .font(.system(size: 14))
                            .foregroundColor(selected.contains(symptom) ? Color(red: 0.91, green: 0.33, blue: 0.48) : .gray)
                            .frame(width: 20)

                        Text(symptom.displayName)
                            .font(IaraFont.body(13))
                            .foregroundColor(selected.contains(symptom) ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18))

                        Spacer()
                    }
                    .padding(IaraSpacing.sm)
                    .background(selected.contains(symptom) ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.gray.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
                    .overlay(
                        RoundedRectangle(cornerRadius: IaraRadius.sm)
                            .strokeBorder(selected.contains(symptom) ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.clear, lineWidth: 1.5)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Energy Selection

struct EnergySelectionView: View {
    @Binding var selected: EnergyLevel?

    var body: some View {
        HStack(spacing: IaraSpacing.xs) {
            ForEach(EnergyLevel.allCases, id: \.self) { level in
                Button {
                    IaraHaptic.light()
                    selected = selected == level ? nil : level
                } label: {
                    Text(level.displayName)
                        .font(IaraFont.caption(11))
                        .foregroundColor(selected == level ? Color(red: 0.91, green: 0.33, blue: 0.48) : .secondary)
                        .padding(.horizontal, IaraSpacing.sm)
                        .padding(.vertical, IaraSpacing.xs)
                        .background(selected == level ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.4) : Color.gray.opacity(0.07))
                        .clipShape(Capsule())
                        .overlay(Capsule().strokeBorder(selected == level ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.clear, lineWidth: 1.5))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Mucus Selection

struct MucusSelectionView: View {
    @Binding var selected: CervicalMucusType?

    var body: some View {
        VStack(spacing: IaraSpacing.sm) {
            ForEach(CervicalMucusType.allCases, id: \.self) { type in
                Button {
                    IaraHaptic.light()
                    selected = selected == type ? nil : type
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(type.displayName)
                                .font(IaraFont.body(14))
                                .foregroundColor(selected == type ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18))

                            Text(type.fertilityIndicator)
                                .font(IaraFont.caption(11))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        if selected == type {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        }
                    }
                    .padding(IaraSpacing.sm)
                    .background(selected == type ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3) : Color.gray.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: IaraRadius.sm))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Basal Temperature Input

struct BasalTemperatureInput: View {
    @Binding var temperature: String

    var body: some View {
        HStack {
            TextField("36,50", text: $temperature)
                .keyboardType(.decimalPad)
                .font(IaraFont.title(24))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

            Text("°C")
                .font(IaraFont.title(24))
                .foregroundColor(.secondary)
        }

        Text("Meça antes de se levantar, após pelo menos 3h de sono contínuo.")
            .font(IaraFont.caption(12))
            .foregroundColor(.secondary)
    }
}

// MARK: - Ovulation Test Selection

struct OvulationTestSelection: View {
    @Binding var selected: OvulationTestResult?

    var body: some View {
        HStack(spacing: IaraSpacing.sm) {
            ForEach(OvulationTestResult.allCases, id: \.self) { result in
                Button {
                    IaraHaptic.light()
                    selected = selected == result ? nil : result
                } label: {
                    Text(result.displayName)
                        .font(IaraFont.caption(12))
                        .foregroundColor(selected == result ? .white : Color(red: 0.10, green: 0.10, blue: 0.18))
                        .padding(.horizontal, IaraSpacing.sm)
                        .padding(.vertical, IaraSpacing.xs)
                        .background(selected == result ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.gray.opacity(0.08))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Libido Slider

struct LibidoSlider: View {
    @Binding var value: Int
    private let labels = ["Nenhuma", "Baixa", "Moderada", "Alta", "Muito Alta"]

    var body: some View {
        VStack(spacing: IaraSpacing.sm) {
            HStack {
                ForEach(1...5, id: \.self) { i in
                    Button {
                        IaraHaptic.light()
                        value = value == i ? 0 : i
                    } label: {
                        Image(systemName: i <= value ? "heart.fill" : "heart")
                            .font(.system(size: 24))
                            .foregroundColor(i <= value ? Color(red: 0.91, green: 0.33, blue: 0.48) : .gray.opacity(0.3))
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }

            if value > 0 {
                Text(labels[min(value - 1, labels.count - 1)])
                    .font(IaraFont.caption())
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Notes Input

struct NotesInput: View {
    @Binding var text: String

    var body: some View {
        TextField("Como você está se sentindo? Algo diferente hoje?", text: $text, axis: .vertical)
            .font(IaraFont.body())
            .lineLimit(3...6)
            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
    }
}
