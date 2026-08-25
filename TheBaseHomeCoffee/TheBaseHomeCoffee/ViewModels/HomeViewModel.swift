import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class HomeViewModel: ObservableObject {
    @Published var userData = UserHomeData()
    @Published var announcements: [Announcement] = []
    @Published var campaigns: [Campaign] = []
    @Published var readAnnouncementIds: Set<String> = []
    @Published var unreadFeedbackReplies: [Feedback] = []
    
    private let auth = Auth.auth()
    private let firestoreService = FirestoreService.shared
    
    private var authListener: AuthStateDidChangeListenerHandle?
    private var snapshotListener: ListenerRegistration?
    private var announcementsListener: ListenerRegistration?
    private var campaignsListener: ListenerRegistration?
    private var feedbackRepliesListener: ListenerRegistration?
    private var notificationsListener: ListenerRegistration?
    private var hasRunMigration = false
    
    @Published var notifications: [NotificationItem] = []
    @Published var isEmailVerified: Bool = false
    
    init() {
        // Sync time with network on start
        NetworkTimeService.shared.syncTime()
        
        // Start listening to Auth changes to recover the active session or clean up
        authListener = auth.addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            // Clean up old listeners and reset state first
            self.snapshotListener?.remove()
            self.announcementsListener?.remove()
            self.campaignsListener?.remove()
            self.feedbackRepliesListener?.remove()
            self.notificationsListener?.remove()
            self.userData = UserHomeData()
            self.announcements = []
            self.campaigns = []
            self.readAnnouncementIds = []
            self.unreadFeedbackReplies = []
            self.notifications = []
            
            if let user = user {
                self.isEmailVerified = user.isEmailVerified
                self.hasRunMigration = false // Reset migration flag on user change
                self.observeUserData(userId: user.uid)
                self.observeAnnouncements()
                self.observeCampaigns()
                self.observeFeedbackNotifications(userId: user.uid)
                self.observeNotifications(userId: user.uid)
            } else {
                self.isEmailVerified = false
            }
        }
    }
    
    private func observeUserData(userId: String) {
        snapshotListener?.remove()
        
        loadReadAnnouncements(userId: userId)
        
        snapshotListener = firestoreService.observeUserData(userId: userId) { [weak self] updatedData in
            DispatchQueue.main.async {
                if let updatedData = updatedData {
                    self?.userData = updatedData
                    self?.isEmailVerified = self?.auth.currentUser?.isEmailVerified ?? false
                    
                    // Run migration once per session
                    if let self = self, !self.hasRunMigration {
                        self.hasRunMigration = true
                        let userName = updatedData.fullName.isEmpty ? (self.auth.currentUser?.displayName ?? "Müşteri") : updatedData.fullName
                        self.firestoreService.migrateOldRewardsToNewSystem(userId: userId, userName: userName) { error in
                            if let error = error {
                                print("Error migrating old rewards: \(error.localizedDescription)")
                            } else {
                                print("Old rewards successfully migrated to the new system.")
                            }
                        }
                    }
                } else {
                    // If the user profile is missing, they were deleted or deactivated. Sign out immediately.
                    print("User profile missing. Signing out...")
                    AuthService.shared.logout()
                }
            }
        }
        
        // Try uploading the cached FCM token if available
        uploadFcmTokenIfAvailable(userId: userId)
    }
    
    private func observeAnnouncements() {
        announcementsListener?.remove()
        
        announcementsListener = firestoreService.observeAnnouncements { [weak self] updatedAnnouncements in
            DispatchQueue.main.async {
                self?.announcements = updatedAnnouncements
            }
        }
    }
    
    private func observeCampaigns() {
        campaignsListener?.remove()
        
        campaignsListener = firestoreService.observeCampaigns { [weak self] updatedCampaigns in
            DispatchQueue.main.async {
                self?.campaigns = updatedCampaigns
            }
        }
    }
    
    private func observeFeedbackNotifications(userId: String) {
        feedbackRepliesListener?.remove()
        feedbackRepliesListener = firestoreService.observeUnreadFeedbackReplies(userId: userId) { [weak self] unreadFeedbacks in
            DispatchQueue.main.async {
                self?.unreadFeedbackReplies = unreadFeedbacks
            }
        }
    }
    
    func markFeedbackReplyAsSeen(feedbackId: String) {
        firestoreService.markFeedbackReplyAsSeen(feedbackId: feedbackId)
    }
    
    private func observeNotifications(userId: String) {
        notificationsListener?.remove()
        notificationsListener = firestoreService.observeNotifications(userId: userId) { [weak self] updatedNotifications in
            DispatchQueue.main.async {
                self?.notifications = updatedNotifications
            }
        }
    }
    
    func markNotificationAsRead(notificationId: String) {
        firestoreService.markNotificationAsRead(notificationId: notificationId) { error in
            if let error = error {
                print("Error marking notification as read: \(error.localizedDescription)")
            }
        }
    }
    
    private func uploadFcmTokenIfAvailable(userId: String) {
        if let cachedToken = UserDefaults.standard.string(forKey: "fcmToken") {
            firestoreService.updateFcmToken(uid: userId, token: cachedToken) { error in
                if let error = error {
                    print("Error updating FCM token on session resume: \(error.localizedDescription)")
                } else {
                    print("Successfully updated FCM token on session resume")
                }
            }
        }
    }
    
    func lockAndSaveWheelReward(reward: String, completion: @escaping (Error?) -> Void) {
        guard let uid = auth.currentUser?.uid else {
            completion(NSError(domain: "HomeViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Oturum bulunamadı."]))
            return
        }
        let name = userData.fullName.isEmpty ? (auth.currentUser?.displayName ?? "Müşteri") : userData.fullName
        
        firestoreService.preSaveWheelReward(userId: uid, reward: reward, currentPoints: userData.points) { [weak self] error in
            if let error = error {
                completion(error)
                return
            }
            
            // Create userRewards record if not "Pas" and not a points reward
            let isPoints = reward.contains("Puan")
            if reward != "Pas" && !isPoints {
                self?.firestoreService.createUserReward(
                    userId: uid,
                    userName: name,
                    sourceType: "wheel",
                    title: reward,
                    description: "Şans Çarkı kazanımıdır. 24 saat içinde kullanılmalıdır.",
                    expiryDuration: 24 * 60 * 60
                ) { rewardError in
                    if let rewardError = rewardError {
                        print("Error generating userReward for wheel: \(rewardError.localizedDescription)")
                    } else {
                        print("Successfully generated userReward document for wheel prize.")
                    }
                    completion(nil)
                }
            } else {
                completion(nil)
            }
        }
    }
    
    func saveWheelReward(reward: String) {
        guard let uid = auth.currentUser?.uid else { return }
        let name = userData.fullName.isEmpty ? (auth.currentUser?.displayName ?? "Müşteri") : userData.fullName
        
        firestoreService.saveWheelReward(userId: uid, reward: reward, currentPoints: userData.points) { [weak self] error in
            if let error = error {
                print("Error saving wheel reward: \(error.localizedDescription)")
            } else {
                print("Successfully saved wheel reward: \(reward)")
                
                // Create userRewards record if not "Pas" and not a points reward
                let isPoints = reward.contains("Puan")
                if reward != "Pas" && !isPoints {
                    self?.firestoreService.createUserReward(
                        userId: uid,
                        userName: name,
                        sourceType: "wheel",
                        title: reward,
                        description: "Şans Çarkı kazanımıdır. 24 saat içinde kullanılmalıdır.",
                        expiryDuration: 24 * 60 * 60
                    ) { rewardError in
                        if let rewardError = rewardError {
                            print("Error generating userReward for wheel: \(rewardError.localizedDescription)")
                        } else {
                            print("Successfully generated userReward document for wheel prize.")
                        }
                    }
                }
            }
        }
    }
    
    func saveBoxReward(reward: String) {
        guard let uid = auth.currentUser?.uid else { return }
        let name = userData.fullName.isEmpty ? (auth.currentUser?.displayName ?? "Müşteri") : userData.fullName
        
        firestoreService.saveBoxReward(userId: uid, reward: reward) { [weak self] error in
            if let error = error {
                print("Error saving box reward: \(error.localizedDescription)")
            } else {
                print("Successfully saved box reward: \(reward)")
                
                // Create userRewards record for mystery box if not a points reward
                let isPoints = reward.contains("Puan")
                if !isPoints {
                    self?.firestoreService.createUserReward(
                        userId: uid,
                        userName: name,
                        sourceType: "mysteryBox",
                        title: reward,
                        description: "Gizemli Kutu kazanımıdır.",
                        expiryDuration: 30 * 24 * 60 * 60
                    ) { rewardError in
                        if let rewardError = rewardError {
                            print("Error generating userReward for mystery box: \(rewardError.localizedDescription)")
                        } else {
                            print("Successfully generated userReward document for mystery box prize.")
                        }
                    }
                }
            }
        }
    }
    
    func deleteAnnouncement(id: String) {
        firestoreService.deleteAnnouncement(id: id) { error in
            if let error = error {
                print("Error deleting announcement: \(error.localizedDescription)")
            } else {
                print("Successfully deleted announcement: \(id)")
            }
        }
    }
    
    func logout() {
        guard let user = auth.currentUser else {
            AuthService.shared.logout()
            return
        }
        
        let uid = user.uid
        let email = user.email ?? ""
        
        firestoreService.logUserActivity(userId: uid, email: email, action: "Çıkış Yapıldı") { [weak self] _ in
            self?.firestoreService.clearFcmToken(uid: uid) { error in
                if let error = error {
                    print("Error clearing FCM token during logout: \(error.localizedDescription)")
                } else {
                    print("Successfully cleared FCM token on logout")
                }
                
                DispatchQueue.main.async {
                    AuthService.shared.logout()
                }
            }
        }
    }
    
    func logProfileActivity(action: String, completion: @escaping (Error?) -> Void = { _ in }) {
        guard let user = auth.currentUser else {
            completion(NSError(domain: "HomeViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı bulunamadı"]))
            return
        }
        firestoreService.logUserActivity(userId: user.uid, email: user.email ?? "", action: action, completion: completion)
    }
    
    func changePassword(currentPassword: String, newPassword: String, completion: @escaping (Result<Void, Error>) -> Void) {
        AuthService.shared.reauthenticate(password: currentPassword) { [weak self] authResult in
            switch authResult {
            case .success:
                AuthService.shared.changePassword(newPassword: newPassword) { passResult in
                    switch passResult {
                    case .success:
                        self?.logProfileActivity(action: "Şifre Değiştirildi") { _ in
                            completion(.success(()))
                        }
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func deleteAccount(currentPassword: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = auth.currentUser else {
            completion(.failure(NSError(domain: "HomeViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Aktif kullanıcı bulunamadı."])))
            return
        }
        
        let uid = user.uid
        let email = user.email ?? ""
        
        AuthService.shared.reauthenticate(password: currentPassword) { [weak self] authResult in
            switch authResult {
            case .success:
                // 1. Log activity
                self?.firestoreService.logUserActivity(userId: uid, email: email, action: "Hesap Silindi") { error in
                    // 2. Delete document in users collection
                    self?.firestoreService.deleteUserData(userId: uid) { dbError in
                        if let dbError = dbError {
                            completion(.failure(dbError))
                            return
                        }
                        
                        // 3. Delete from Firebase Auth
                        AuthService.shared.deleteAccount { deleteResult in
                            completion(deleteResult)
                        }
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    private func loadReadAnnouncements(userId: String) {
        let array = UserDefaults.standard.stringArray(forKey: "readAnnouncements_\(userId)") ?? []
        self.readAnnouncementIds = Set(array)
    }
    
    func markAllAnnouncementsAsRead() {
        guard let uid = auth.currentUser?.uid else { return }
        let currentIds = announcements.map { $0.id }
        var updatedSet = readAnnouncementIds
        for id in currentIds {
            updatedSet.insert(id)
        }
        readAnnouncementIds = updatedSet
        UserDefaults.standard.set(Array(updatedSet), forKey: "readAnnouncements_\(uid)")
    }
    
    var unreadAnnouncementsCount: Int {
        return announcements.filter { !readAnnouncementIds.contains($0.id) }.count
    }
    
    func claimCoffeeReward(completion: @escaping (Error?) -> Void) {
        guard let user = auth.currentUser else {
            completion(NSError(domain: "HomeViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı oturumu bulunamadı."]))
            return
        }
        let uid = user.uid
        let name = userData.fullName.isEmpty ? (user.displayName ?? "Müşteri") : userData.fullName
        let email = user.email ?? ""
        
        firestoreService.claimLoyaltyCoffeeReward(userId: uid, userName: name, userEmail: email, completion: completion)
    }
    
    func sendEmailVerification(completion: @escaping (Result<Void, Error>) -> Void) {
        AuthService.shared.sendEmailVerification { [weak self] result in
            if case .success = result {
                self?.firestoreService.logUserActivity(
                    userId: self?.auth.currentUser?.uid ?? "",
                    email: self?.auth.currentUser?.email ?? "",
                    action: "E-posta Doğrulama İstendi",
                    completion: { _ in }
                )
            }
            completion(result)
        }
    }
    
    func checkEmailVerificationStatus(completion: @escaping (Bool) -> Void) {
        AuthService.shared.reloadUser { [weak self] _ in
            let verified = AuthService.shared.isEmailVerified()
            DispatchQueue.main.async {
                self?.isEmailVerified = verified
                completion(verified)
            }
        }
    }
    
    deinit {
        if let authListener = authListener {
            auth.removeStateDidChangeListener(authListener)
        }
        snapshotListener?.remove()
        announcementsListener?.remove()
        campaignsListener?.remove()
        feedbackRepliesListener?.remove()
        notificationsListener?.remove()
    }
}
