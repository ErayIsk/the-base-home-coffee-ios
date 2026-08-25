import Foundation

struct OrderItem: Codable, Identifiable, Hashable {
    var id: String { productId }
    let productId: String
    let productName: String
    let price: Double
    let quantity: Int
}

struct Order: Codable, Identifiable {
    let id: String
    let userId: String
    let items: [OrderItem]
    let totalAmount: Double
    let status: String // "PENDING", "PREPARING", "READY", "COMPLETED", "CANCELLED"
    let createdAt: Int64
    
    init(id: String = "", userId: String, items: [OrderItem], totalAmount: Double, status: String = "PENDING", createdAt: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        self.id = id
        self.userId = userId
        self.items = items
        self.totalAmount = totalAmount
        self.status = status
        self.createdAt = createdAt
    }
}
