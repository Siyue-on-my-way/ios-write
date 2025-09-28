import SwiftUI

struct ArticlesView: View {
    let book: Book
    let volume: Volume
    @State private var articles: [Article] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    private let service = ArticleService(api: APIClient(baseURL: AppEnvironment.baseURL))

    var body: some View {
        List(articles) { article in
            NavigationLink(destination: EditorView(articleTitle: article.title, initialText: article.contentRaw, isMarkdown: article.type == "markdown")) {
                VStack(alignment: .leading) {
                    Text(article.title).font(.headline)
                    HStack(spacing: 12) {
                        Text("Words: \(article.wordCount)").font(.caption)
                        if let updated = article.updatedAt { Text(updated.formatted()).font(.caption).foregroundStyle(.secondary) }
                    }
                }
            }
        }
        .navigationTitle(volume.name)
        .overlay { if isLoading { ProgressView() } }
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            articles = try await service.listArticles(volumeId: volume.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ArticlesView(
            book: Book(id: UUID(), clientId: UUID(), name: "Demo Book", createdAt: nil, updatedAt: nil),
            volume: Volume(id: UUID(), clientId: UUID(), book: UUID(), name: "Vol 1", sortIndex: 0, createdAt: nil, updatedAt: nil)
        )
    }
}
