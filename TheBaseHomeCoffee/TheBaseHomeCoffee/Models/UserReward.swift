import Foundation

struct UserReward: Identifiable, Equatable {
    var id: String { rewardId }
    
    let rewardId: String
    let userId: String
    let userName: String
    let sourceType: String // "wheel", "mysteryBox", "adminGift", "campaign"
    let rewardTitle: String
    let rewardDescription: String
    let createdAt: Int64
    let expiresAt: Int64
    var used: Bool
    var usedAt: Int64?
    var usedBy: String?
    var status: String // "active", "used", "expired"
}
