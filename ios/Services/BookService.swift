import Foundation

final class BookService {
    private let api: APIClient

    init(api: APIClient) {
        self.api = api
    }

    func listBooks() async throws -> [Book] {
        struct Response: Codable { let results: [Book]?; let count: Int? }
        // DRF router for list likely returns plain list; try flexible decoding
        do {
            return try await api.get("/api/v1/books/") as [Book]
        } catch {
            let resp: Response = try await api.get("/api/v1/books/")
            return resp.results ?? []
        }
    }
}
