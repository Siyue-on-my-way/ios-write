import Foundation
import SwiftUI

final class LibraryStore: ObservableObject {
    enum SortMode: String, CaseIterable { case updatedAt, createdAt, title }

    @Published var books: [Book] = []
    @Published var volumes: [Volume] = []
    @Published var articles: [Article] = []
    @Published var currentBookId: UUID?
    @Published var sortMode: SortMode = .updatedAt

    init() {
        seedSample()
    }

    var currentBook: Book? { books.first { $0.id == currentBookId } }

    var totalArticlesCount: Int { articles.count }

    func volumesForCurrentBook() -> [Volume] {
        guard let bookId = currentBookId else { return [] }
        return volumes.filter { $0.book == bookId }.sorted { $0.sortIndex < $1.sortIndex }
    }

    func articles(in volumeId: UUID) -> [Article] {
        let items = articles.filter { $0.volume == volumeId }
        switch sortMode {
        case .updatedAt:
            return items.sorted { ($0.updatedAt ?? .distantPast) > ($1.updatedAt ?? .distantPast) }
        case .createdAt:
            return items.sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
        case .title:
            return items.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    // MARK: - Reorder Volumes
    func moveVolumes(from source: IndexSet, to destination: Int) {
        var vols = volumesForCurrentBook()
        vols.move(fromOffsets: source, toOffset: destination)
        // apply back to main array with new sortIndex
        for (idx, vol) in vols.enumerated() {
            if let i = volumes.firstIndex(where: { $0.id == vol.id }) {
                volumes[i] = Volume(id: volumes[i].id, clientId: volumes[i].clientId, book: volumes[i].book, name: volumes[i].name, sortIndex: idx, createdAt: volumes[i].createdAt, updatedAt: Date())
            }
        }
        objectWillChange.send()
    }

    // MARK: - Flattened Items for Article Reorder
    enum LibraryItem: Identifiable, Hashable { case header(Volume), article(Article)
        var id: UUID { switch self { case .header(let v): return v.id; case .article(let a): return a.id } }
    }

    func flattenedItems() -> [LibraryItem] {
        var items: [LibraryItem] = []
        for v in volumesForCurrentBook() {
            items.append(.header(v))
            for a in articles(in: v.id) { items.append(.article(a)) }
        }
        return items
    }

    func apply(flatItems: [LibraryItem]) {
        // Interpret order and volume membership by scanning headers
        var newArticles: [Article] = []
        var currentVolume: Volume?
        var perVolumeIndex: [UUID: Int] = [:]
        for item in flatItems {
            switch item {
            case .header(let v):
                currentVolume = v
                if perVolumeIndex[v.id] == nil { perVolumeIndex[v.id] = 0 }
            case .article(var a):
                guard let v = currentVolume else { continue }
                a = Article(id: a.id, clientId: a.clientId, book: v.book, volume: v.id, title: a.title, type: a.type, contentRaw: a.contentRaw, contentHTML: a.contentHTML, wordCount: a.wordCount, sortIndex: perVolumeIndex[v.id] ?? 0, createdAt: a.createdAt, updatedAt: Date())
                perVolumeIndex[v.id, default: 0] += 1
                newArticles.append(a)
            }
        }
        // keep other fields for non-current-book volumes (if any)
        let other = articles.filter { art in !(volumesForCurrentBook().map{ $0.id }.contains(art.volume)) }
        articles = newArticles + other
        objectWillChange.send()
    }

    // MARK: - Sample Data
    private func seedSample() {
        let bookId = UUID()
        let now = Date()
        let book = Book(id: bookId, clientId: UUID(), name: "纯纯写作", createdAt: now, updatedAt: now)
        books = [book]
        currentBookId = bookId
        let v1 = Volume(id: UUID(), clientId: UUID(), book: bookId, name: "卷 1", sortIndex: 0, createdAt: now, updatedAt: now)
        let v2 = Volume(id: UUID(), clientId: UUID(), book: bookId, name: "卷 2", sortIndex: 1, createdAt: now, updatedAt: now)
        let v3 = Volume(id: UUID(), clientId: UUID(), book: bookId, name: "读书小记", sortIndex: 2, createdAt: now, updatedAt: now)
        volumes = [v1, v2, v3]
        func art(_ title: String, vol: Volume, words: Int, idx: Int) -> Article {
            Article(id: UUID(), clientId: UUID(), book: bookId, volume: vol.id, title: title, type: "markdown", contentRaw: "# \(title)\n示例内容...", contentHTML: "", wordCount: words, sortIndex: idx, createdAt: now, updatedAt: now)
        }
        articles = [
            art("如你所愿", vol: v1, words: 914, idx: 0),
            art("纯纯写作-愿文字带我们穿越时光，连接过去...", vol: v1, words: 1515, idx: 1),
            art("冯思越的阅读1", vol: v3, words: 523, idx: 0),
            art("冯思越的阅读2", vol: v3, words: 529, idx: 1)
        ]
    }
}
