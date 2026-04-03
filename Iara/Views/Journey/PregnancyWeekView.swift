import SwiftUI
import SwiftData

struct PregnancyWeekView: View {

    let profile: UserProfile?
    @State private var showDiary = false
    private let predictionService = CyclePredictionService()

    private var gestationalWeek: Int {
        guard let startDate = profile?.pregnancyStartDate else { return 8 }
        let days = startDate.daysBetween(Date())
        return max(1, min(42, days / 7 + 1))
    }

    private var weekInfo: PregnancyWeekInfo {
        predictionService.pregnancyWeekInfo(for: gestationalWeek)
    }

    var body: some View {
        VStack(spacing: IaraSpacing.lg) {

            // Week Header
            PregnancyWeekHeader(week: gestationalWeek, babySize: weekInfo.babySize)
                .padding(.horizontal, IaraSpacing.md)

            // Baby development
            PregnancyDevelopmentCard(weekInfo: weekInfo)
                .padding(.horizontal, IaraSpacing.md)

            // Mother changes
            VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                HStack {
                    Image(systemName: "heart.text.square.fill")
                        .foregroundColor(Color(red: 0.61, green: 0.44, blue: 0.83))
                    Text("O que está mudando em você")
                        .font(IaraFont.headline())
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                }

                Text(weekInfo.motherChanges)
                    .font(IaraFont.body(14))
                    .foregroundColor(.secondary)
            }
            .iaraCard()
            .padding(.horizontal, IaraSpacing.md)

            // Prenatal checkups
            if !weekInfo.prenatalCheckups.isEmpty {
                PrenatalCheckupsCard(checkups: weekInfo.prenatalCheckups)
                    .padding(.horizontal, IaraSpacing.md)
            }

            // Tips
            PregnancyTipsCard(tips: weekInfo.tips)
                .padding(.horizontal, IaraSpacing.md)

            // Diary button
            Button {
                showDiary = true
            } label: {
                HStack {
                    Image(systemName: "book.fill")
                    Text("Abrir Diário da Gestação")
                        .font(IaraFont.headline())
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(LinearGradient(
                    colors: [Color(red: 0.61, green: 0.44, blue: 0.83), Color(red: 0.91, green: 0.33, blue: 0.48)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .clipShape(RoundedRectangle(cornerRadius: IaraRadius.full))
                .shadow(color: Color(red: 0.61, green: 0.44, blue: 0.83).opacity(0.4), radius: 12)
            }
            .padding(.horizontal, IaraSpacing.md)
        }
        .sheet(isPresented: $showDiary) {
            PregnancyDiaryView()
        }
    }
}

// MARK: - Week Header

struct PregnancyWeekHeader: View {
    let week: Int
    let babySize: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: IaraRadius.xl)
                .fill(LinearGradient(
                    colors: [Color(red: 0.61, green: 0.44, blue: 0.83), Color(red: 0.91, green: 0.33, blue: 0.48)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))

            VStack(spacing: IaraSpacing.sm) {
                Text("Semana \(week)")
                    .font(IaraFont.display(36))
                    .foregroundColor(.white)

                Text("de gravidez")
                    .font(IaraFont.body())
                    .foregroundColor(.white.opacity(0.8))

                Divider()
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, IaraSpacing.xl)

                VStack(spacing: 4) {
                    Text("Tamanho do bebê")
                        .font(IaraFont.caption(12))
                        .foregroundColor(.white.opacity(0.7))
                    Text(babySize)
                        .font(IaraFont.headline())
                        .foregroundColor(.white)
                }
            }
            .padding(IaraSpacing.xl)
        }
        .shadow(color: Color(red: 0.61, green: 0.44, blue: 0.83).opacity(0.4), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Development Card

struct PregnancyDevelopmentCard: View {
    let weekInfo: PregnancyWeekInfo

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack {
                Text("🍼")
                    .font(.system(size: 24))
                Text("Desenvolvendo-se esta semana")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            Text(weekInfo.babyDevelopment)
                .font(IaraFont.body())
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
        .iaraCard()
    }
}

// MARK: - Prenatal Checkups

struct PrenatalCheckupsCard: View {
    let checkups: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack {
                Image(systemName: "stethoscope")
                    .foregroundColor(Color(red: 0.32, green: 0.79, blue: 0.55))
                Text("Exames e consultas desta semana")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            ForEach(checkups, id: \.self) { checkup in
                HStack(alignment: .top, spacing: IaraSpacing.sm) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.32, green: 0.79, blue: 0.55))
                        .padding(.top, 2)
                    Text(checkup)
                        .font(IaraFont.body(14))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                }
            }
        }
        .iaraCard()
    }
}

// MARK: - Tips Card

struct PregnancyTipsCard: View {
    let tips: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Color(red: 0.96, green: 0.72, blue: 0.20))
                Text("Dicas para esta semana")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            ForEach(tips, id: \.self) { tip in
                HStack(alignment: .top, spacing: IaraSpacing.sm) {
                    Text("•")
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                    Text(tip)
                        .font(IaraFont.body(14))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                }
            }
        }
        .iaraCard()
    }
}

// MARK: - Pregnancy Diary

struct PregnancyDiaryView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(
        filter: #Predicate<DiaryEntry> { $0.isPregnancyDiary == true },
        sort: \DiaryEntry.date, order: .reverse
    ) private var entries: [DiaryEntry]

    @State private var showNewEntry = false

    var body: some View {
        NavigationStack {
            List {
                if entries.isEmpty {
                    IaraEmptyState(
                        icon: "book.fill",
                        title: "Seu diário da gestação",
                        subtitle: "Registre cada semana, cada emoção, cada movimento. Memórias que você vai querer guardar para sempre. 💗",
                        actionTitle: "Primeiro registro",
                        action: { showNewEntry = true }
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(entries) { entry in
                        DiaryEntryRow(entry: entry)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Diário da Gestação")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showNewEntry = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showNewEntry) {
            NewDiaryEntryView(isPregnancyDiary: true)
        }
    }
}
