import Foundation

struct Campaign: Codable, Identifiable, Equatable {
    let id: String
    let badge: String
    let title: String
    let description: String
    let createdAt: Int64
}
