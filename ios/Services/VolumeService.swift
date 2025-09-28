import Foundation

final class VolumeService {
    private let api: APIClient
    init(api: APIClient) { self.api = api }

    func listVolumes(bookId: UUID) async throws -> [Volume] {
        // DRF 默认 list 不按书籍过滤；此处示例用 ?book=<id>，后端可按需支持
        do {
            return try await api.get("/api/v1/volumes/?book=\(bookId.uuidString)") as [Volume]
        } catch {
            // 兼容 plain list
            let vols: [Volume] = try await api.get("/api/v1/volumes/")
            return vols.filter { $0.book == bookId }
        }
    }
}
