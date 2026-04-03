import SwiftUI

struct SUSGuideView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var selectedExam: SUSExamGuide? = nil
    @State private var searchText = ""

    private var guides: [SUSExamGuide] { ContentService.shared.susGuides() }

    private var filteredGuides: [SUSExamGuide] {
        if searchText.isEmpty { return guides }
        return guides.filter {
            $0.examName.localizedCaseInsensitiveContains(searchText) ||
            $0.condition.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Header
                    VStack(spacing: IaraSpacing.md) {
                        HStack(spacing: IaraSpacing.md) {
                            Text("🏥")
                                .font(.system(size: 44))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Como Pedir pelo SUS")
                                    .font(IaraFont.title())
                                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                                Text("Guia completo de exames de saúde reprodutiva")
                                    .font(IaraFont.body(14))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: IaraSpacing.sm) {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(Color(red: 0.14, green: 0.55, blue: 0.27))
                            Text("Todos os exames abaixo são garantidos pelo SUS. Você tem direito!")
                                .font(IaraFont.body(13))
                                .foregroundColor(Color(red: 0.14, green: 0.55, blue: 0.27))
                        }
                        .padding(IaraSpacing.sm)
                        .background(Color(red: 0.14, green: 0.55, blue: 0.27).opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
                    }
                    .padding(.horizontal, IaraSpacing.md)

                    // Exam list
                    VStack(spacing: IaraSpacing.md) {
                        ForEach(filteredGuides) { guide in
                            Button {
                                IaraHaptic.light()
                                selectedExam = guide
                            } label: {
                                SUSExamCard(guide: guide)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, IaraSpacing.md)

                    // Footer note
                    VStack(spacing: IaraSpacing.sm) {
                        Text("⚖️ Base legal")
                            .font(IaraFont.headline(14))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        Text("O atendimento no SUS é garantido pela Constituição Federal (art. 196) e pelas Leis 8.080/1990 (Lei Orgânica da Saúde) e 9.263/1996 (Planejamento Familiar). Em caso de negativa, solicite o Código de Justificativa de Internação (CJI) por escrito ou acione a Ouvidoria do SUS: 136.")
                            .font(IaraFont.body(13))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .iaraCard()
                    .padding(.horizontal, IaraSpacing.md)

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(.top, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .searchable(text: $searchText, prompt: "Buscar exame ou condição...")
            .navigationTitle("Guia SUS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
            .sheet(item: $selectedExam) { guide in
                SUSExamDetailView(guide: guide)
            }
        }
    }
}

// MARK: - Exam Card

struct SUSExamCard: View {
    let guide: SUSExamGuide

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            HStack {
                Text(guide.examName)
                    .font(IaraFont.headline(15))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 12))
                    Text("SUS")
                        .font(IaraFont.caption(11))
                        .fontWeight(.bold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(red: 0.14, green: 0.55, blue: 0.27))
                .clipShape(Capsule())
            }

            Text(guide.condition)
                .font(IaraFont.body(13))
                .foregroundColor(.secondary)
                .lineLimit(2)

            HStack {
                Spacer()
                HStack(spacing: 4) {
                    Text("Ver como pedir")
                        .font(IaraFont.caption(12))
                        .fontWeight(.medium)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11))
                }
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
            }
        }
        .iaraCard()
    }
}

// MARK: - Exam Detail

struct SUSExamDetailView: View {

    let guide: SUSExamGuide
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: IaraSpacing.lg) {

                    // Header
                    VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                        HStack {
                            Text(guide.examName)
                                .font(IaraFont.title())
                                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                            Spacer()

                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.seal.fill")
                                Text("Coberto pelo SUS")
                                    .font(IaraFont.caption(11))
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color(red: 0.14, green: 0.55, blue: 0.27))
                            .clipShape(Capsule())
                        }

                        Text(guide.condition)
                            .font(IaraFont.body())
                            .foregroundColor(.secondary)
                    }

                    // How to request
                    SUSInfoSection(
                        icon: "building.2.fill",
                        color: Color(red: 0.14, green: 0.55, blue: 0.27),
                        title: "Como solicitar na UBS",
                        content: guide.howToRequest
                    )

                    // Preparation
                    SUSInfoSection(
                        icon: "checklist",
                        color: Color(red: 0.42, green: 0.72, blue: 0.96),
                        title: "Preparação",
                        content: guide.preparation
                    )

                    // Frequency
                    SUSInfoSection(
                        icon: "calendar.badge.clock",
                        color: Color(red: 0.61, green: 0.44, blue: 0.83),
                        title: "Frequência",
                        content: guide.frequency
                    )

                    // Rights reminder
                    HStack(alignment: .top, spacing: IaraSpacing.sm) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(Color(red: 0.96, green: 0.72, blue: 0.20))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Seus direitos")
                                .font(IaraFont.headline(14))
                                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                            Text("Se o exame for negado, peça a negativa por escrito. Você pode acionar a Ouvidoria do SUS pelo número 136 ou a Defensoria Pública de saúde do seu estado.")
                                .font(IaraFont.body(13))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(IaraSpacing.md)
                    .background(Color(red: 0.96, green: 0.72, blue: 0.20).opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(IaraSpacing.md)
            }
            .background(Color.white)
            .navigationTitle(guide.examName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }
}

struct SUSInfoSection: View {
    let icon: String
    let color: Color
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            HStack(spacing: IaraSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(color)
                Text(title)
                    .font(IaraFont.headline(15))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            Text(content)
                .font(IaraFont.body(14))
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
        .padding(IaraSpacing.md)
        .background(color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
    }
}
