import SwiftUI

struct LearnView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @State private var selectedCategory: ArticleContent.ArticleCategory? = nil
    @State private var selectedArticle: ArticleContent? = nil
    @State private var showSUSGuide = false
    @State private var showAskIara = false
    @State private var searchText = ""

    private var articles: [ArticleContent] { ContentService.shared.articles() }

    private var filteredArticles: [ArticleContent] {
        var result = articles
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.subtitle.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IaraSpacing.lg) {

                    // Ask Iara banner
                    AskIaraBanner { showAskIara = true }
                        .padding(.horizontal, IaraSpacing.md)

                    // SUS Guide banner
                    SUSGuideBanner { showSUSGuide = true }
                        .padding(.horizontal, IaraSpacing.md)

                    // Category filter
                    CategoryFilter(selected: $selectedCategory)

                    // Articles
                    VStack(spacing: IaraSpacing.md) {
                        ForEach(filteredArticles) { article in
                            Button {
                                if article.isPremium && appViewModel.requiresPremium(for: .advancedPrediction) {
                                    appViewModel.showPaywall = true
                                } else {
                                    selectedArticle = article
                                }
                            } label: {
                                ArticleCard(article: article)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, IaraSpacing.md)

                    Spacer(minLength: IaraSpacing.xl)
                }
                .padding(.top, IaraSpacing.md)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .searchable(text: $searchText, prompt: "Buscar artigos...")
            .navigationTitle("Aprenda")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedArticle) { article in
                ArticleDetailView(article: article)
            }
            .sheet(isPresented: $showSUSGuide) {
                SUSGuideView()
            }
            .sheet(isPresented: $showAskIara) {
                AskIaraView()
            }
        }
    }
}

// MARK: - Ask Iara Banner

struct AskIaraBanner: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: IaraSpacing.md) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.iaraGradient)
                        .frame(width: 52, height: 52)
                    Text("🌸")
                        .font(.system(size: 26))
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("Pergunte à Iara")
                            .font(IaraFont.headline(15))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        PremiumBadge()
                    }
                    Text("Tire suas dúvidas sobre saúde reprodutiva")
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

// MARK: - SUS Guide Banner

struct SUSGuideBanner: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: IaraSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: IaraRadius.md)
                        .fill(Color(red: 0.14, green: 0.55, blue: 0.27))
                        .frame(width: 52, height: 52)

                    Text("🏥")
                        .font(.system(size: 26))
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("Como Pedir pelo SUS")
                            .font(IaraFont.headline(15))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                        IaraTag(text: "Grátis", color: Color(red: 0.14, green: 0.55, blue: 0.27))
                    }
                    Text("Guia de exames, como solicitar e quais são cobertos")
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

// MARK: - Category Filter

struct CategoryFilter: View {
    @Binding var selected: ArticleContent.ArticleCategory?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: IaraSpacing.sm) {
                CategoryChip(title: "Todos", isSelected: selected == nil) {
                    selected = nil
                }

                ForEach(ArticleContent.ArticleCategory.allCases, id: \.self) { category in
                    CategoryChip(title: category.rawValue, isSelected: selected == category) {
                        selected = selected == category ? nil : category
                    }
                }
            }
            .padding(.horizontal, IaraSpacing.md)
        }
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            IaraHaptic.light()
            action()
        }) {
            Text(title)
                .font(IaraFont.caption(13))
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : Color(red: 0.10, green: 0.10, blue: 0.18))
                .padding(.horizontal, IaraSpacing.md)
                .padding(.vertical, IaraSpacing.sm)
                .background(isSelected ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.06), radius: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Article Card

struct ArticleCard: View {
    let article: ArticleContent

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.sm) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        IaraTag(text: article.category.rawValue, color: Color(red: 0.91, green: 0.33, blue: 0.48))
                        if article.isPremium { PremiumBadge() }
                    }

                    Text(article.title)
                        .font(IaraFont.headline())
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        .lineLimit(2)
                }

                Spacer()
            }

            Text(article.subtitle)
                .font(IaraFont.body(14))
                .foregroundColor(.secondary)
                .lineLimit(2)

            HStack {
                Image(systemName: "clock")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                Text("\(article.readingTimeMinutes) min de leitura")
                    .font(IaraFont.caption(12))
                    .foregroundColor(.secondary)
            }
        }
        .iaraCard()
    }
}

// MARK: - Article Detail

struct ArticleDetailView: View {

    let article: ArticleContent
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: IaraSpacing.lg) {

                    // Category + premium badge
                    HStack {
                        IaraTag(text: article.category.rawValue, color: Color(red: 0.91, green: 0.33, blue: 0.48))
                        if article.isPremium { PremiumBadge() }
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                            Text("\(article.readingTimeMinutes) min")
                                .font(IaraFont.caption(12))
                        }
                        .foregroundColor(.secondary)
                    }

                    // Title
                    Text(article.title)
                        .font(IaraFont.display(26))
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                    Text(article.subtitle)
                        .font(IaraFont.body())
                        .foregroundColor(.secondary)
                        .italic()

                    Divider()

                    // Content with basic markdown rendering
                    ArticleContentView(content: article.content)
                }
                .padding(IaraSpacing.md)
            }
            .background(Color.white)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }
}

struct ArticleContentView: View {
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            ForEach(paragraphs, id: \.self) { paragraph in
                if paragraph.hasPrefix("**") && paragraph.hasSuffix("**") {
                    Text(paragraph.replacingOccurrences(of: "**", with: ""))
                        .font(IaraFont.headline())
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        .padding(.top, IaraSpacing.sm)
                } else if paragraph.hasPrefix("•") {
                    HStack(alignment: .top, spacing: IaraSpacing.sm) {
                        Circle()
                            .fill(Color(red: 0.91, green: 0.33, blue: 0.48))
                            .frame(width: 6, height: 6)
                            .padding(.top, 8)
                        Text(paragraph.dropFirst(2))
                            .font(IaraFont.body())
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                    }
                } else if !paragraph.isEmpty {
                    Text(paragraph)
                        .font(IaraFont.body())
                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                        .lineSpacing(6)
                }
            }
        }
    }

    private var paragraphs: [String] {
        content.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
    }
}
