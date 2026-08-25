import Foundation

struct Feedback: Codable, Identifiable, Equatable {
    let id: String
    let userId: String
    let userName: String
    let userEmail: String
    let type: String // "Şikayet", "Öneri", "Teşekkür"
    let subject: String
    let message: String
    let createdAt: Int64
    let status: String // "PENDING", "REVIEWED"
    let isAnonymous: Bool
    let adminReply: String?
    let adminRepliedAt: Int64?
    let replySeenByUser: Bool?
    
    init(id: String = "", userId: String = "", userName: String = "", userEmail: String = "", type: String = "Öneri", subject: String = "", message: String = "", createdAt: Int64 = Int64(Date().timeIntervalSince1970 * 1000), status: String = "PENDING", isAnonymous: Bool = false, adminReply: String? = nil, adminRepliedAt: Int64? = nil, replySeenByUser: Bool? = nil) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.userEmail = userEmail
        self.type = type
        self.subject = subject
        self.message = message
        self.createdAt = createdAt
        self.status = status
        self.isAnonymous = isAnonymous
        self.adminReply = adminReply
        self.adminRepliedAt = adminRepliedAt
        self.replySeenByUser = replySeenByUser
    }
    
    enum CodingKeys: String, CodingKey {
        case id, userId, userName, userEmail, type, subject, message, createdAt, status, isAnonymous, adminReply, adminRepliedAt, replySeenByUser
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decode(String.self, forKey: .userId)
        userName = try container.decode(String.self, forKey: .userName)
        userEmail = try container.decode(String.self, forKey: .userEmail)
        type = try container.decode(String.self, forKey: .type)
        subject = try container.decode(String.self, forKey: .subject)
        message = try container.decode(String.self, forKey: .message)
        createdAt = try container.decode(Int64.self, forKey: .createdAt)
        status = try container.decode(String.self, forKey: .status)
        isAnonymous = try container.decodeIfPresent(Bool.self, forKey: .isAnonymous) ?? false
        adminReply = try container.decodeIfPresent(String.self, forKey: .adminReply)
        adminRepliedAt = try container.decodeIfPresent(Int64.self, forKey: .adminRepliedAt)
        replySeenByUser = try container.decodeIfPresent(Bool.self, forKey: .replySeenByUser)
    }
}

