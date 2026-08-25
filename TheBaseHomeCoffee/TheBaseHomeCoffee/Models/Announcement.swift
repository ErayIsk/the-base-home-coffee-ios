import Foundation

struct Announcement: Codable, Identifiable, Equatable {
    var id: String { idString }
    let idString: String
    let title: String
    let body: String
    let createdAt: Int64
    let sent: Bool
    
    init(id: String, title: String, body: String, createdAt: Int64, sent: Bool) {
        self.idString = id
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.sent = sent
    }
    
    enum CodingKeys: String, CodingKey {
        case idString = "id"
        case title, body, createdAt, sent
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        idString = try container.decode(String.self, forKey: .idString)
        title = try container.decode(String.self, forKey: .title)
        body = try container.decode(String.self, forKey: .body)
        createdAt = try container.decode(Int64.self, forKey: .createdAt)
        sent = try container.decode(Bool.self, forKey: .sent)
    }
}
