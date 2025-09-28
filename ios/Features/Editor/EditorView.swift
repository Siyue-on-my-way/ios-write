import SwiftUI

struct EditorView: View {
    @State var articleTitle: String
    @State var text: String
    @State var isMarkdown: Bool
    @State private var showPreview = false

    init(articleTitle: String = "Untitled", initialText: String = "", isMarkdown: Bool = false) {
        self._articleTitle = State(initialValue: articleTitle)
        self._text = State(initialValue: initialText)
        self._isMarkdown = State(initialValue: isMarkdown)
    }

    var body: some View {
        VStack(spacing: 0) {
            if showPreview {
                ScrollView { Text(text).textSelection(.enabled).padding() }
            } else {
                TextEditor(text: $text).padding(.horizontal, 8)
            }
            toolbar
        }
        .navigationTitle(articleTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var toolbar: some View {
        HStack {
            Button { showPreview.toggle() } label: { Image(systemName: showPreview ? "doc.text" : "doc.text.magnifyingglass") }
            Spacer()
            Button { UIPasteboard.general.string = text } label: { Image(systemName: "doc.on.doc") }
            Spacer()
            Button { text = "" } label: { Image(systemName: "trash") }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }
}

#Preview { NavigationStack { EditorView() } }
