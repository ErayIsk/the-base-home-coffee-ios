import SwiftUI
import Combine

class PushNotificationManager: ObservableObject {
    static let shared = PushNotificationManager()
    
    @Published var pendingScreenToNavigate: AppScreen? = nil
    
    private init() {}
    
    func handleNotificationClick(type: String) {
        print("Handling push notification click of type: \(type)")
        
        switch type {
        case "feedback":
            pendingScreenToNavigate = .feedback
        case "announcement", "general":
            pendingScreenToNavigate = .announcements
        default:
            pendingScreenToNavigate = .home
        }
    }
    
    func clearPendingNavigation() {
        pendingScreenToNavigate = nil
    }
}
