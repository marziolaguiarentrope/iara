import SwiftUI
import SwiftData

struct DiaryView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @Query(
        filter: #Predicate<DiaryEntry> { $0.isPregnancyDiary == false },
        sort: \DiaryEntry.date,
        order: .reverse
    ) private var entries: [DiaryEntry]

    @State private var showNewEntry = false
    @State private var showMedicalReport = false

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    IaraEmptyState(
                        icon: "book.pages",
                        title: "Seu diário pessoal",
                        subtitle: "Um espaço só seu para registrar emoções, pensamentos e vivências da sua jornada. 💗",
                        actionTitle: "Primeiro registro",
                        action: { showNewEntry = true }
                    )
                } else {
                    ScrollView {
                        VStack(spacing: IaraSpacing.md) {
                            // Medical report card
                            MedicalReportBanner {
                                if appViewModel.attemptPremiumFeature(.medicalReport) {
                                    showMedicalReport = true
                                }
                            }
                            .padding(.horizontal, IaraSpacing.md)
                            .padding(.top, IaraSpacing.md)

                            // Diary entries
                            ForEach(entries) { entry in
                                DiaryEntryRow(entry: entry)
                                    .padding(.horizontal, IaraSpacing.md)
                            }

                            Spacer(minLength: IaraSpacing.xl)
                        }
                    }
                }
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Diário")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: ProfileView()) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showNewEntry = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 18))
                            .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                    }
                }
            }
        }
        .sheet(isPresented: $showNewEntry) {
            NewDiaryEntryView(isPregnancyDiary: false)
        }
        .sheet(isPresented: $showMedicalReport) {
            MedicalReportView()
        }
    }
}

// MARK: - Medical Report Banner

struct MedicalReportBanner: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: IaraSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: IaraRadius.md)
                        .fill(Color(red: 0.42, green: 0.72, blue: 0.96))
                        .frame(width: 52, height: 52)

                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("Relatório para Médica")
                            .font(IaraFont.headline(15))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        PremiumBadge()
                    }
                    Text("Exporte um PDF com todo o seu histórico")
                        .font(IaraFont.body(13))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .iaraCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Diary Entry Row

struct DiaryEntryRow: View {
    let entry: DiaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            HStack {
                Text(entry.date.longDateString)
                    .font(IaraFont.caption(12))
                    .foregroundColor(.secondary)

                Spacer()

                if let mood = entry.mood, let moodType = MoodType(rawValue: mood) {
                    Text(moodType.emoji)
                        .font(.system(size: 18))
                }
            }

            if !entry.title.isEmpty {
                Text(entry.title)
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            Text(entry.content)
                .font(IaraFont.body(14))
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .iaraCard()
    }
}

// MARK: - New Diary Entry

struct NewDiaryEntryView: View {

    let isPregnancyDiary: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var title = ""
    @State private var content = ""
    @State private var selectedMood: MoodType?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Title
                    TextField("Título (opcional)", text: $title)
                        .font(IaraFont.title(20))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        .padding(IaraSpacing.md)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
                        .shadow(color: .black.opacity(0.05), radius: 8)

                    // Mood
                    VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                        Text("Como você está?")
                            .font(IaraFont.headline(14))
                            .foregroundColor(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: IaraSpacing.sm) {
                                ForEach(MoodType.allCases, id: \.self) { mood in
                                    Button {
                                        selectedMood = selectedMood == mood ? nil : mood
                                    } label: {
                                        VStack(spacing: 4) {
                                            Text(mood.emoji)
                                                .font(.system(size: 28))
                                            Text(mood.displayName)
                                                .font(IaraFont.caption(10))
                                                .foregroundColor(selectedMood == mood ? Color(red: 0.91, green: 0.33, blue: 0.48) : .secondary)
                                        }
                                        .padding(IaraSpacing.sm)
                                        .background(selectedMood == mood ? Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.4) : Color.white)
                                        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: IaraRadius.md)
                                                .strokeBorder(selectedMood == mood ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.clear, lineWidth: 1.5)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                    }

                    // Content
                    VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                        Text("O que você quer registrar?")
                            .font(IaraFont.headline(14))
                            .foregroundColor(.secondary)

                        TextField("Escreva aqui seus pensamentos, emoções, o que aconteceu hoje...", text: $content, axis: .vertical)
                            .font(IaraFont.body())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                            .lineLimit(8...20)
                            .padding(IaraSpacing.md)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
                            .shadow(color: .black.opacity(0.05), radius: 8)
                    }

                    Spacer(minLength: IaraSpacing.xxl)
                }
                .padding(IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Novo Registro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundColor(.secondary)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        saveEntry()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                    .disabled(content.isEmpty)
                }
            }
        }
    }

    private func saveEntry() {
        let entry = DiaryEntry(
            date: Date(),
            title: title,
            content: content,
            mood: selectedMood?.rawValue,
            isPregnancyDiary: isPregnancyDiary
        )
        context.insert(entry)
        try? context.save()
        IaraHaptic.success()
        dismiss()
    }
}
