import Foundation

struct Book: Codable, Identifiable, Hashable {
    let id: UUID
    let clientId: UUID
    let name: String
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case clientId = "client_id"
        case name
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct Volume: Codable, Identifiable, Hashable {
    let id: UUID
    let clientId: UUID
    let book: UUID
    let name: String
    let sortIndex: Int
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case clientId = "client_id"
        case book
        case name
        case sortIndex = "sort_index"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct Article: Codable, Identifiable, Hashable {
    let id: UUID
    let clientId: UUID
    let book: UUID
    let volume: UUID
    let title: String
    let type: String
    let contentRaw: String
    let contentHTML: String
    let wordCount: Int
    let sortIndex: Int
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case clientId = "client_id"
        case book
        case volume
        case title
        case type
        case contentRaw = "content_raw"
        case contentHTML = "content_html"
        case wordCount = "word_count"
        case sortIndex = "sort_index"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
