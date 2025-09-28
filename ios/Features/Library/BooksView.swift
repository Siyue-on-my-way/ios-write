import SwiftUI

struct BooksView: View {
    @State private var books: [Book] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    private let bookService: BookService = BookService(api: APIClient(baseURL: AppEnvironment.baseURL))

    var body: some View {
        List {
            if let message = errorMessage {
                Text(message).foregroundStyle(.red)
            }
            ForEach(books) { book in
                NavigationLink(value: book) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(book.name).font(.headline)
                        if let updated = book.updatedAt {
                            Text(updated.formatted()).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Books")
        .navigationDestination(for: Book.self) { book in
            VolumesView(book: book)
        }
        .overlay { if isLoading { ProgressView() } }
        .task { await load() }
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: {}) { Image(systemName: "plus") } } }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            books = try await bookService.listBooks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview { NavigationStack { BooksView() } }
