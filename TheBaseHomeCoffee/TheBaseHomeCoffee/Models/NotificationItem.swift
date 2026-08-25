import Foundation

struct NotificationItem: Identifiable, Codable {
    let id: String
    let userId: String
    let title: String
    let body: String
    let type: String
    var isRead: Bool
    let createdAt: Int64
    
    var timeFormatted: String {
        let date = Date(timeIntervalSince1970: TimeInterval(createdAt) / 1000.0)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}
