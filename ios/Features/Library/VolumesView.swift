import SwiftUI

struct VolumesView: View {
    let book: Book
    @State private var volumes: [Volume] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    private let service = VolumeService(api: APIClient(baseURL: AppEnvironment.baseURL))

    var body: some View {
        List(volumes) { volume in
            NavigationLink(value: volume) {
                VStack(alignment: .leading) {
                    Text(volume.name).font(.headline)
                    Text("Sort: \(volume.sortIndex)").font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(book.name)
        .navigationDestination(for: Volume.self) { vol in
            ArticlesView(book: book, volume: vol)
        }
        .overlay { if isLoading { ProgressView() } }
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            volumes = try await service.listVolumes(bookId: book.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview { NavigationStack { VolumesView(book: Book(id: UUID(), clientId: UUID(), name: "Demo", createdAt: nil, updatedAt: nil)) } }
