import Foundation

struct User: Codable, Identifiable, Equatable {
    var id: String { uid }
    let uid: String
    let fullName: String
    let email: String
    let phoneNumber: String
    let points: Int
    let role: String // "user", "admin", "owner"
    let gifts: [String]
    let hasSpunWheel: Bool
    let wheelReward: String
    
    init(uid: String, fullName: String, email: String, phoneNumber: String = "", points: Int = 0, role: String = "user", gifts: [String] = [], hasSpunWheel: Bool = false, wheelReward: String = "") {
        self.uid = uid
        self.fullName = fullName
        self.email = email
        self.phoneNumber = phoneNumber
        self.points = points
        self.role = role
        self.gifts = gifts
        self.hasSpunWheel = hasSpunWheel
        self.wheelReward = wheelReward
    }
    
    enum CodingKeys: String, CodingKey {
        case uid, fullName, email, phoneNumber, points, role, gifts, hasSpunWheel, wheelReward
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        uid = try container.decode(String.self, forKey: .uid)
        fullName = try container.decode(String.self, forKey: .fullName)
        email = try container.decode(String.self, forKey: .email)
        phoneNumber = try container.decodeIfPresent(String.self, forKey: .phoneNumber) ?? ""
        points = try container.decode(Int.self, forKey: .points)
        role = try container.decode(String.self, forKey: .role)
        gifts = try container.decodeIfPresent([String].self, forKey: .gifts) ?? []
        hasSpunWheel = try container.decodeIfPresent(Bool.self, forKey: .hasSpunWheel) ?? false
        wheelReward = try container.decodeIfPresent(String.self, forKey: .wheelReward) ?? ""
    }
}

