import SwiftUI

struct SearchView: View {
    @EnvironmentObject var store: LibraryStore
    @State private var query: String = ""
    @State private var history: [String] = []

    var results: [(Article, Volume)] {
        guard !query.isEmpty else { return [] }
        let vols = Dictionary(uniqueKeysWithValues: store.volumes.map { ($0.id, $0) })
        return store.articles.compactMap { a in
            let hay = (a.title + "\n" + a.contentRaw).lowercased()
            if hay.contains(query.lowercased()), let v = vols[a.volume] { return (a, v) }
            return nil
        }
    }

    var body: some View {
        List {
            Section { HStack {
                TextField("搜索", text: $query).textInputAutocapitalization(.never)
                if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill") } }
            } }
            if query.isEmpty {
                Section("搜索历史") {
                    ForEach(history, id: \.self) { item in
                        Button(item) { query = item }
                    }
                }
            } else {
                Section("结果") {
                    ForEach(results, id: \.0.id) { (a, v) in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(a.title).bold()
                            Text(v.name).font(.caption).foregroundStyle(.secondary)
                            Highlighted(text: snippet(from: a), keyword: query)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }.onTapGesture { pushHistory(query) }
                    }
                }
            }
        }
        .navigationTitle(store.currentBook?.name ?? "搜索")
    }

    private func pushHistory(_ q: String) {
        guard !q.isEmpty else { return }
        history.removeAll { $0 == q }
        history.insert(q, at: 0)
        if history.count > 10 { history.removeLast() }
    }

    private func snippet(from a: Article) -> String {
        let s = a.contentRaw
        if let r = s.range(of: query, options: .caseInsensitive) {
            let start = s.index(r.lowerBound, offsetBy: -10, limitedBy: s.startIndex) ?? s.startIndex
            let end = s.index(r.upperBound, offsetBy: 40, limitedBy: s.endIndex) ?? s.endIndex
            return String(s[start..<end])
        }
        return String(s.prefix(60))
    }
}

struct Highlighted: View {
    let text: String
    let keyword: String
    var body: some View {
        let parts = text.components(separatedBy: keyword)
        return parts.enumerated().reduce(Text("")) { acc, elem in
            let (idx, part) = elem
            if idx < parts.count - 1 {
                return acc + Text(part) + Text(keyword).foregroundColor(.yellow)
            } else {
                return acc + Text(part)
            }
        }
    }
}

#Preview { NavigationStack { SearchView().environmentObject(LibraryStore()) } }
