import SwiftUI

private struct VolumeNode: Identifiable, Hashable {
    var id: UUID { volume.id }
    let volume: Volume
    var expanded: Bool = true
}

enum ReorderMode { case none, volumes, articles }

struct LibrarySidebarView: View {
    @EnvironmentObject var store: LibraryStore
    @EnvironmentObject var appState: AppState
    @State private var nodes: [VolumeNode] = []
    @State private var mode: ReorderMode = .none
    @State private var flatItems: [LibraryStore.LibraryItem] = []
    @State private var showSortMenu = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            content
        }
        .onAppear { reloadNodes() }
        .onChange(of: store.volumes) { _ in reloadNodes() }
        .onChange(of: store.articles) { _ in if mode == .articles { flatItems = store.flattenedItems() } }
    }

    private var header: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("篇章(\(store.totalArticlesCount))").bold()
                Text(store.currentBook?.name ?? "").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { appState.selectedTab = 1 } label: { Image(systemName: "magnifyingglass") }
            Button { toggleListMode() } label: { Image(systemName: "list.bullet") }
            Button { showSortMenu.toggle() } label: { Image(systemName: "line.3.horizontal.decrease") }
                .contextMenu(menuItems: sortMenu)
            Button { /* more */ } label: { Image(systemName: "ellipsis") }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    @ViewBuilder private func sortMenu() -> some View {
        Button("按更新时间") { store.sortMode = .updatedAt }
        Button("按创建时间") { store.sortMode = .createdAt }
        Button("按标题") { store.sortMode = .title }
    }

    @ViewBuilder private var content: some View {
        switch mode {
        case .none:
            normalList
        case .volumes:
            reorderVolumes
        case .articles:
            reorderArticles
        }
    }

    private var normalList: some View {
        List {
            ForEach($nodes) { $node in
                Section {
                    if node.expanded {
                        ForEach(store.articles(in: node.volume.id)) { article in
                            ArticleSnippetRow(article: article)
                        }
                    }
                } header: {
                    VolumeHeaderRow(
                        title: node.volume.name,
                        expanded: $node.expanded,
                        onAdd: {})
                        .textCase(nil)
                }
            }
        }.listStyle(.plain)
    }

    private var reorderVolumes: some View {
        List {
            Section {
                let vols = store.volumesForCurrentBook()
                ForEach(vols) { vol in
                    HStack {
                        Image(systemName: "ellipsis").rotationEffect(.degrees(90))
                            .foregroundStyle(.secondary)
                        Text(vol.name).bold()
                        Spacer()
                    }
                }
                .onMove(perform: store.moveVolumes)
            } header: { Text("修改卷的顺序").textCase(nil) }
        }
        .toolbar { EditButton() }
    }

    private var reorderArticles: some View {
        List {
            ForEach(flatItems, id: \.id) { item in
                switch item {
                case .header(let vol):
                    HStack {
                        Image(systemName: "chevron.down").font(.subheadline).foregroundStyle(.secondary)
                        Text(vol.name).bold()
                        Spacer()
                    }.listRowBackground(Color.clear)
                case .article(let a):
                    HStack {
                        Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
                        Text(a.title).lineLimit(1)
                        Spacer()
                    }
                }
            }
            .onMove { indices, newOffset in
                var temp = flatItems
                temp.move(fromOffsets: indices, toOffset: newOffset)
                flatItems = temp
                store.apply(flatItems: flatItems)
            }
        }
        .toolbar { EditButton() }
        .onAppear { flatItems = store.flattenedItems() }
    }

    private func toggleListMode() {
        switch mode {
        case .none: mode = .articles
        case .articles: mode = .volumes
        case .volumes: mode = .none
        }
        if mode == .articles { flatItems = store.flattenedItems() }
    }

    private func reloadNodes() {
        nodes = store.volumesForCurrentBook().map { VolumeNode(volume: $0, expanded: true) }
    }
}

private struct VolumeHeaderRow: View {
    let title: String
    @Binding var expanded: Bool
    var onAdd: () -> Void

    var body: some View {
        HStack {
            Button(action: { expanded.toggle() }) {
                Image(systemName: expanded ? "chevron.down" : "chevron.right")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }.buttonStyle(.plain)
            Text(title).font(.subheadline).bold()
            Spacer()
            Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
            Button(action: onAdd) { Image(systemName: "plus") }.buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

private struct ArticleSnippetRow: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(article.title).font(.body).bold().lineLimit(1)
            Text(snippet).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            HStack(spacing: 8) {
                Text(footer).font(.caption2).foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding(.vertical, 6)
    }

    private var snippet: String {
        let s = article.contentRaw.trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? article.contentHTML.replacingOccurrences(of: "\\n", with: " ") : s
    }

    private var footer: String {
        let words = article.wordCount
        if let d = article.updatedAt {
            let df = DateFormatter(); df.dateFormat = "MM-dd HH:mm"
            return "更新于 " + df.string(from: d) + ", \(words) 字"
        }
        return "\(words) 字"
    }
}

#Preview { NavigationStack { LibrarySidebarView().environmentObject(LibraryStore()).environmentObject(AppState()) } }
