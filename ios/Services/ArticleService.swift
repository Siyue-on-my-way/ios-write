import Foundation

final class ArticleService {
    private let api: APIClient
    init(api: APIClient) { self.api = api }

    func listArticles(volumeId: UUID) async throws -> [Article] {
        do {
            return try await api.get("/api/v1/articles/?volume=\(volumeId.uuidString)") as [Article]
        } catch {
            let arts: [Article] = try await api.get("/api/v1/articles/")
            return arts.filter { $0.volume == volumeId }
        }
    }
}
