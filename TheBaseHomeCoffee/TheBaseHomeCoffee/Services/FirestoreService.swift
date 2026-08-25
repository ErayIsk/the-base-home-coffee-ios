import Foundation
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

class FirestoreService {
    static let shared = FirestoreService()
    
    private let db = Firestore.firestore()
    
    private init() {}
    
    // 1. Fetch products from database
    func getActiveProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        db.collection("products")
            .whereField("isActive", isEqualTo: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let products = documents.compactMap { doc -> Product? in
                    let data = doc.data()
                    let productId = doc.documentID
                    let name = data["name"] as? String ?? ""
                    let desc = data["desc"] as? String ?? ""
                    let price = data["price"] as? Double ?? 0.0
                    let img = data["img"] as? String ?? ""
                    let category = data["category"] as? String ?? "Genel"
                    
                    return Product(id: productId, name: name, description: desc, price: price, imageUrl: img, category: category)
                }
                
                completion(.success(products))
            }
    }
    
    // 2. Submit shopping orders
    func placeOrder(order: Order, completion: @escaping (Error?) -> Void) {
        let orderId = order.id.isEmpty ? UUID().uuidString : order.id
        
        let itemsMap = order.items.map { item -> [String: Any] in
            return [
                "productId": item.productId,
                "productName": item.productName,
                "price": item.price,
                "quantity": item.quantity
            ]
        }
        
        let orderMap: [String: Any] = [
            "id": orderId,
            "userId": order.userId,
            "items": itemsMap,
            "totalAmount": order.totalAmount,
            "status": order.status,
            "createdAt": order.createdAt
        ]
        
        db.collection("orders").document(orderId).setData(orderMap, completion: completion)
    }
    
    // 3. Fetch orders list
    func getUserOrders(userId: String, completion: @escaping (Result<[Order], Error>) -> Void) {
        db.collection("orders")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let orders = documents.compactMap { doc -> Order? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let userId = data["userId"] as? String ?? ""
                    let totalAmount = data["totalAmount"] as? Double ?? 0.0
                    let status = data["status"] as? String ?? "PENDING"
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    
                    let itemsArray = data["items"] as? [[String: Any]] ?? []
                    let items = itemsArray.compactMap { itemData -> OrderItem? in
                        let productId = itemData["productId"] as? String ?? ""
                        let productName = itemData["productName"] as? String ?? ""
                        let price = itemData["price"] as? Double ?? 0.0
                        let quantity = itemData["quantity"] as? Int ?? 0
                        return OrderItem(productId: productId, productName: productName, price: price, quantity: quantity)
                    }
                    
                    return Order(id: id, userId: userId, items: items, totalAmount: totalAmount, status: status, createdAt: createdAt)
                }
                .sorted(by: { $0.createdAt > $1.createdAt })
                
                completion(.success(orders))
            }
    }
    
    // 4. Submit suggestions & complaints
    func submitFeedback(feedback: Feedback, completion: @escaping (Error?) -> Void) {
        let feedbackId = feedback.id.isEmpty ? db.collection("feedbacks").document().documentID : feedback.id
        
        var feedbackMap: [String: Any] = [
            "id": feedbackId,
            "userId": feedback.userId,
            "userName": feedback.userName,
            "userEmail": feedback.userEmail,
            "type": feedback.type,
            "subject": feedback.subject,
            "message": feedback.message,
            "createdAt": feedback.createdAt,
            "status": feedback.status,
            "isAnonymous": feedback.isAnonymous
        ]
        
        if let reply = feedback.adminReply {
            feedbackMap["adminReply"] = reply
        }
        if let repliedAt = feedback.adminRepliedAt {
            feedbackMap["adminRepliedAt"] = repliedAt
        }
        
        db.collection("feedbacks").document(feedbackId).setData(feedbackMap, completion: completion)
    }
    
    // 5. Save Çarkıfelek (Wheel of Fortune) Reward and update points (Capped at 200)
    func saveWheelReward(userId: String, reward: String, currentPoints: Int, completion: @escaping (Error?) -> Void) {
        var addedPoints = 0
        if reward == "+50 Puan" { addedPoints = 50 }
        else if reward == "+10 Puan" { addedPoints = 10 }
        
        let currentTime = NetworkTimeService.shared.getTrustedTimeMs()
        let userRef = db.collection("users").document(userId)
        
        userRef.getDocument { snapshot, error in
            if let error = error {
                completion(error)
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                completion(NSError(domain: "FirestoreService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı bulunamadı."]))
                return
            }
            
            var updates: [String: Any] = [
                "hasSpunWheel": true,
                "lastSpinTimestamp": currentTime,
                "wheelReward": reward
            ]
            
            let dbPoints = data["points"] as? Int ?? currentPoints
            if addedPoints > 0 {
                updates["points"] = min(200, dbPoints + addedPoints)
            }
            
            if reward != "Pas" && addedPoints == 0 {
                updates["gifts"] = FieldValue.arrayUnion([reward])
            }
            
            userRef.updateData(updates, completion: completion)
        }
    }
    
    // 5b. Reset user wheel spin (Admin action)
    func resetUserWheelSpin(uid: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(uid).updateData([
            "hasSpunWheel": false,
            "wheelReward": "",
            "lastSpinTimestamp": 0
        ], completion: completion)
    }
    
    // 5c. Pre-save wheel spin result immediately (Security feature)
    func preSaveWheelReward(userId: String, reward: String, currentPoints: Int, completion: @escaping (Error?) -> Void) {
        var addedPoints = 0
        if reward == "+50 Puan" { addedPoints = 50 }
        else if reward == "+10 Puan" { addedPoints = 10 }
        
        let currentTime = NetworkTimeService.shared.getTrustedTimeMs()
        let userRef = db.collection("users").document(userId)
        
        userRef.getDocument { [weak self] snapshot, error in
            if let error = error {
                completion(error)
                return
            }
            
            guard let self = self else {
                completion(NSError(domain: "FirestoreService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Internal state error."]))
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                completion(NSError(domain: "FirestoreService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı bulunamadı."]))
                return
            }
            
            var updates: [String: Any] = [
                "hasSpunWheel": true,
                "lastSpinTimestamp": currentTime,
                "wheelReward": reward
            ]
            
            let dbPoints = data["points"] as? Int ?? currentPoints
            if addedPoints > 0 {
                updates["points"] = min(200, dbPoints + addedPoints)
            }
            
            if reward != "Pas" && addedPoints == 0 {
                updates["gifts"] = FieldValue.arrayUnion([reward])
            }
            
            self.db.collection("users").document(userId).updateData(updates, completion: completion)
        }
    }
    
    // 6. Observe real-time user data (Points & Wheels updates)
    func observeUserData(userId: String, onChange: @escaping (UserHomeData?) -> Void) -> ListenerRegistration {
        return db.collection("users").document(userId).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self, let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                onChange(nil)
                return
            }
            
            var name = data["fullName"] as? String ?? ""
            if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                if let currentUser = Auth.auth().currentUser {
                    if let displayName = currentUser.displayName, !displayName.isEmpty {
                        name = displayName
                    } else if let email = currentUser.email {
                        let lowerEmail = email.lowercased()
                        if lowerEmail == "eray.isik.08@outlook.com" {
                            name = "Eray Işık"
                        } else if lowerEmail == "semihkaragoz22@icloud.com" {
                            name = "Semih Karagöz"
                        } else {
                            name = "Misafir"
                        }
                    } else {
                        name = "Misafir"
                    }
                } else {
                    name = "Misafir"
                }
                self.db.collection("users").document(userId).updateData(["fullName": name])
            }
            
            var points = data["points"] as? Int ?? 0
            
            // Self-Healing points cap (200 maximum)
            if points > 200 {
                points = 200
                self.db.collection("users").document(userId).updateData(["points": 200])
            }
            
            let hasSpunWheel = data["hasSpunWheel"] as? Bool ?? false
            let wheelReward = data["wheelReward"] as? String ?? ""
            var role = data["role"] as? String ?? "user"
            let email = data["email"] as? String ?? ""
            
            // Auto-promote owner/admin email to admin role
            let lowercaseEmail = email.lowercased()
            if (lowercaseEmail == "eray.isik.08@outlook.com" || lowercaseEmail == "semihkaragoz22@icloud.com") && role != "admin" && role != "owner" {
                role = "admin"
                self.db.collection("users").document(userId).updateData(["role": "admin"])
            }
            
            // Safe timestamp conversion with Timestamp object support
            var lastSpinTimestamp: Int64 = 0
            if let timestampNum = data["lastSpinTimestamp"] as? NSNumber {
                lastSpinTimestamp = timestampNum.int64Value
            } else if let timestampStr = data["lastSpinTimestamp"] as? String {
                lastSpinTimestamp = Int64(timestampStr) ?? 0
            } else if let timestampObj = data["lastSpinTimestamp"] as? Timestamp {
                lastSpinTimestamp = Int64(timestampObj.dateValue().timeIntervalSince1970 * 1000)
            }
            
            let gifts = data["gifts"] as? [String] ?? []
            
            var lastBoxOpenTimestamp: Int64 = 0
            if let timestampNum = data["lastBoxOpenTimestamp"] as? NSNumber {
                lastBoxOpenTimestamp = timestampNum.int64Value
            } else if let timestampStr = data["lastBoxOpenTimestamp"] as? String {
                lastBoxOpenTimestamp = Int64(timestampStr) ?? 0
            } else if let timestampObj = data["lastBoxOpenTimestamp"] as? Timestamp {
                lastBoxOpenTimestamp = Int64(timestampObj.dateValue().timeIntervalSince1970 * 1000)
            }
            
            let boxReward = data["boxReward"] as? String ?? ""
            
            let userHomeData = UserHomeData(
                fullName: name,
                points: points,
                hasSpunWheel: hasSpunWheel,
                wheelReward: wheelReward,
                role: role,
                lastSpinTimestamp: lastSpinTimestamp,
                gifts: gifts,
                lastBoxOpenTimestamp: lastBoxOpenTimestamp,
                boxReward: boxReward
            )
            
            onChange(userHomeData)
        }
    }
    
    // 7. Observe feedbacks in real time for Admins (Notification helpers)
    func observeAllFeedbacks(onChange: @escaping ([Feedback]) -> Void) -> ListenerRegistration {
        return db.collection("feedbacks")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let feedbacks = documents.compactMap { doc -> Feedback? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let userId = data["userId"] as? String ?? ""
                    let userName = data["userName"] as? String ?? ""
                    let userEmail = data["userEmail"] as? String ?? ""
                    let type = data["type"] as? String ?? "Öneri"
                    let subject = data["subject"] as? String ?? ""
                    let message = data["message"] as? String ?? ""
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    let status = data["status"] as? String ?? "PENDING"
                    let isAnonymous = data["isAnonymous"] as? Bool ?? false
                    let adminReply = data["adminReply"] as? String
                    let adminRepliedAt = data["adminRepliedAt"] as? Int64
                    let replySeenByUser = data["replySeenByUser"] as? Bool
                    
                    return Feedback(id: id, userId: userId, userName: userName, userEmail: userEmail, type: type, subject: subject, message: message, createdAt: createdAt, status: status, isAnonymous: isAnonymous, adminReply: adminReply, adminRepliedAt: adminRepliedAt, replySeenByUser: replySeenByUser)
                }
                
                onChange(feedbacks)
            }
    }
    
    // 8. Update feedback status
    func updateFeedbackStatus(feedbackId: String, newStatus: String, completion: @escaping (Error?) -> Void) {
        db.collection("feedbacks").document(feedbackId).updateData([
            "status": newStatus
        ], completion: completion)
    }
    
    // 8b. Reply to feedback (Admin action)
    func replyToFeedback(feedbackId: String, reply: String, completion: @escaping (Error?) -> Void) {
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        db.collection("feedbacks").document(feedbackId).updateData([
            "adminReply": reply,
            "adminRepliedAt": currentTime,
            "status": "REVIEWED",
            "replySeenByUser": false
        ], completion: completion)
    }
    
    // 8c. Observe unread feedback replies for a user
    func observeUnreadFeedbackReplies(userId: String, onChange: @escaping ([Feedback]) -> Void) -> ListenerRegistration {
        return db.collection("feedbacks")
            .whereField("userId", isEqualTo: userId)
            .whereField("status", isEqualTo: "REVIEWED")
            .whereField("replySeenByUser", isEqualTo: false)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let feedbacks = documents.compactMap { doc -> Feedback? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let userId = data["userId"] as? String ?? ""
                    let userName = data["userName"] as? String ?? ""
                    let userEmail = data["userEmail"] as? String ?? ""
                    let type = data["type"] as? String ?? "Öneri"
                    let subject = data["subject"] as? String ?? ""
                    let message = data["message"] as? String ?? ""
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    let status = data["status"] as? String ?? "PENDING"
                    let isAnonymous = data["isAnonymous"] as? Bool ?? false
                    let adminReply = data["adminReply"] as? String
                    let adminRepliedAt = data["adminRepliedAt"] as? Int64
                    let replySeenByUser = data["replySeenByUser"] as? Bool ?? false
                    
                    return Feedback(id: id, userId: userId, userName: userName, userEmail: userEmail, type: type, subject: subject, message: message, createdAt: createdAt, status: status, isAnonymous: isAnonymous, adminReply: adminReply, adminRepliedAt: adminRepliedAt, replySeenByUser: replySeenByUser)
                }
                onChange(feedbacks)
            }
    }
    
    // 8d. Mark feedback reply as seen by user
    func markFeedbackReplyAsSeen(feedbackId: String, completion: @escaping (Error?) -> Void = { _ in }) {
        db.collection("feedbacks").document(feedbackId).updateData([
            "replySeenByUser": true
        ], completion: completion)
    }
    
    // 8e. Observe feedbacks for a specific user
    func observeUserFeedbacks(userId: String, onChange: @escaping ([Feedback]) -> Void) -> ListenerRegistration {
        return db.collection("feedbacks")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let feedbacks = documents.compactMap { doc -> Feedback? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let userId = data["userId"] as? String ?? ""
                    let userName = data["userName"] as? String ?? ""
                    let userEmail = data["userEmail"] as? String ?? ""
                    let type = data["type"] as? String ?? "Öneri"
                    let subject = data["subject"] as? String ?? ""
                    let message = data["message"] as? String ?? ""
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    let status = data["status"] as? String ?? "PENDING"
                    let isAnonymous = data["isAnonymous"] as? Bool ?? false
                    let adminReply = data["adminReply"] as? String
                    let adminRepliedAt = data["adminRepliedAt"] as? Int64
                    let replySeenByUser = data["replySeenByUser"] as? Bool ?? false
                    
                    return Feedback(id: id, userId: userId, userName: userName, userEmail: userEmail, type: type, subject: subject, message: message, createdAt: createdAt, status: status, isAnonymous: isAnonymous, adminReply: adminReply, adminRepliedAt: adminRepliedAt, replySeenByUser: replySeenByUser)
                }
                
                onChange(feedbacks)
            }
    }
    
    // 9. Fetch all users for Admin User Management
    func getAllUsers(completion: @escaping (Result<[User], Error>) -> Void) {
        db.collection("users").getDocuments { snapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion(.success([]))
                return
            }
            
            let users = documents.compactMap { doc -> User? in
                let data = doc.data()
                let uid = doc.documentID
                let fullName = data["fullName"] as? String ?? "Misafir"
                let email = data["email"] as? String ?? ""
                let points = data["points"] as? Int ?? 0
                let role = data["role"] as? String ?? "user"
                let gifts = data["gifts"] as? [String] ?? []
                let hasSpunWheel = data["hasSpunWheel"] as? Bool ?? false
                let wheelReward = data["wheelReward"] as? String ?? ""
                
                return User(uid: uid, fullName: fullName, email: email, points: points, role: role, gifts: gifts, hasSpunWheel: hasSpunWheel, wheelReward: wheelReward)
            }
            
            completion(.success(users))
        }
    }
    
    // 10. Update user role (Admin action)
    func updateUserRole(uid: String, newRole: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(uid).updateData([
            "role": newRole
        ], completion: completion)
    }
    
    // 11. Add a new product (Admin action)
    func addProduct(product: Product, completion: @escaping (Error?) -> Void) {
        let productMap: [String: Any] = [
            "name": product.name,
            "desc": product.description,
            "price": product.price,
            "img": product.imageUrl,
            "category": product.category,
            "isActive": true
        ]
        
        db.collection("products").addDocument(data: productMap) { error in
            completion(error)
        }
    }
    
    // 11b. Update an existing product (Admin action)
    func updateProduct(product: Product, completion: @escaping (Error?) -> Void) {
        let productMap: [String: Any] = [
            "name": product.name,
            "desc": product.description,
            "price": product.price,
            "img": product.imageUrl,
            "category": product.category
        ]
        
        db.collection("products").document(product.id).updateData(productMap) { error in
            completion(error)
        }
    }
    
    // 11c. Soft-delete / deactivate a product (Admin action)
    func deleteProduct(productId: String, completion: @escaping (Error?) -> Void) {
        db.collection("products").document(productId).updateData([
            "isActive": false
        ]) { error in
            completion(error)
        }
    }
    
    // 11d. Upload product image to Firebase Storage
    func uploadProductImage(productId: String, imageData: Data, completion: @escaping (Result<String, Error>) -> Void) {
        // Explicitly initialize with the standard bucket URL to prevent SDK URL-resolution bugs
        let bucketUrl = "gs://thebasehomecoffee-74bb7.firebasestorage.app"
        let storage = Storage.storage(url: bucketUrl)
        let storageRef = storage.reference().child("product_images/\(productId).jpg")
        
        // Define metadata with the correct content type
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        storageRef.putData(imageData, metadata: metadata) { metadata, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            storageRef.downloadURL { url, error in
                if let error = error {
                    completion(.failure(error))
                } else if let downloadURL = url {
                    completion(.success(downloadURL.absoluteString))
                }
            }
        }
    }
    
    // 12. Update user's FCM device token
    func updateFcmToken(uid: String, token: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(uid).updateData([
            "fcmToken": token
        ], completion: completion)
    }
    
    // 13. Clear user's FCM device token on logout
    func clearFcmToken(uid: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(uid).updateData([
            "fcmToken": FieldValue.delete()
        ], completion: completion)
    }
    
    // 14. Create a broadcast notification (Admin action)
    func createBroadcastNotification(title: String, body: String, completion: @escaping (Error?) -> Void) {
        let broadcastId = db.collection("broadcasts").document().documentID
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        
        let broadcastMap: [String: Any] = [
            "id": broadcastId,
            "title": title,
            "body": body,
            "createdAt": currentTime,
            "sent": false
        ]
        
        db.collection("broadcasts").document(broadcastId).setData(broadcastMap, completion: completion)
    }
    
    // 14b. Create targeted push notification request (triggers Cloud Function backend)
    func createNotificationRequest(title: String, body: String, targetType: String, targetUserIds: [String], targetGroup: String, senderId: String, completion: @escaping (Error?) -> Void) {
        let requestId = db.collection("notificationRequests").document().documentID
        let requestMap: [String: Any] = [
            "id": requestId,
            "title": title,
            "body": body,
            "targetType": targetType,
            "targetUserIds": targetUserIds,
            "targetGroup": targetGroup,
            "notificationType": "general",
            "senderId": senderId,
            "processed": false,
            "createdAt": Int64(Date().timeIntervalSince1970 * 1000)
        ]
        db.collection("notificationRequests").document(requestId).setData(requestMap, completion: completion)
    }
    
    // 15. Observe announcements in real time
    func observeAnnouncements(onChange: @escaping ([Announcement]) -> Void) -> ListenerRegistration {
        return db.collection("broadcasts")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let announcements = documents.compactMap { doc -> Announcement? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let title = data["title"] as? String ?? ""
                    let body = data["body"] as? String ?? ""
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    let sent = data["sent"] as? Bool ?? false
                    
                    return Announcement(id: id, title: title, body: body, createdAt: createdAt, sent: sent)
                }
                
                onChange(announcements)
            }
    }
    
    // 15b. Observe notifications for a specific user in real time
    func observeNotifications(userId: String, onChange: @escaping ([NotificationItem]) -> Void) -> ListenerRegistration {
        return db.collection("notifications")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let notifications = documents.compactMap { doc -> NotificationItem? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let uId = data["userId"] as? String ?? ""
                    let title = data["title"] as? String ?? ""
                    let body = data["body"] as? String ?? ""
                    let type = data["type"] as? String ?? "general"
                    let isRead = data["isRead"] as? Bool ?? false
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    
                    return NotificationItem(id: id, userId: uId, title: title, body: body, type: type, isRead: isRead, createdAt: createdAt)
                }
                
                onChange(notifications)
            }
    }
    
    // 15c. Mark notification as read
    func markNotificationAsRead(notificationId: String, completion: @escaping (Error?) -> Void) {
        db.collection("notifications").document(notificationId).updateData([
            "isRead": true
        ], completion: completion)
    }
    
    // 16. Update user points (Admin action - Capped at 200)
    func updateUserPoints(uid: String, newPoints: Int, completion: @escaping (Error?) -> Void) {
        let cappedPoints = min(200, newPoints)
        db.collection("users").document(uid).updateData([
            "points": cappedPoints
        ], completion: completion)
    }
    
    // 17. Update user gifts/rewards (Admin action)
    func updateUserGifts(uid: String, newGifts: [String], completion: @escaping (Error?) -> Void) {
        db.collection("users").document(uid).updateData([
            "gifts": newGifts
        ], completion: completion)
    }
    
    // 18. Save Mystery Box Reward and update points (Capped at 200)
    func saveBoxReward(userId: String, reward: String, completion: @escaping (Error?) -> Void) {
        var addedPoints = 0
        if reward == "+25 Puan" { addedPoints = 25 }
        else if reward == "+50 Puan" { addedPoints = 50 }
        else if reward == "+100 Puan" { addedPoints = 100 }
        
        let currentTime = NetworkTimeService.shared.getTrustedTimeMs()
        let userRef = db.collection("users").document(userId)
        
        userRef.getDocument { snapshot, error in
            if let error = error {
                completion(error)
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                completion(NSError(domain: "FirestoreService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı bulunamadı."]))
                return
            }
            
            var updates: [String: Any] = [
                "lastBoxOpenTimestamp": currentTime,
                "boxReward": reward
            ]
            
            let dbPoints = data["points"] as? Int ?? 0
            if addedPoints > 0 {
                updates["points"] = min(200, dbPoints + addedPoints)
            }
            
            if addedPoints == 0 {
                updates["gifts"] = FieldValue.arrayUnion([reward])
            }
            
            userRef.updateData(updates, completion: completion)
        }
    }
    
    // 19. Delete an announcement
    func deleteAnnouncement(id: String, completion: @escaping (Error?) -> Void) {
        db.collection("broadcasts").document(id).delete(completion: completion)
    }
    
    // 20. Observe campaigns in real time
    func observeCampaigns(onChange: @escaping ([Campaign]) -> Void) -> ListenerRegistration {
        return db.collection("campaigns")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let campaigns = documents.compactMap { doc -> Campaign? in
                    let data = doc.data()
                    let id = data["id"] as? String ?? doc.documentID
                    let badge = data["badge"] as? String ?? ""
                    let title = data["title"] as? String ?? ""
                    let description = data["description"] as? String ?? ""
                    let createdAt = data["createdAt"] as? Int64 ?? 0
                    
                    return Campaign(id: id, badge: badge, title: title, description: description, createdAt: createdAt)
                }
                
                onChange(campaigns)
            }
    }
    
    // 21. Add campaign
    func addCampaign(campaign: Campaign, completion: @escaping (Error?) -> Void) {
        let campaignMap: [String: Any] = [
            "id": campaign.id,
            "badge": campaign.badge,
            "title": campaign.title,
            "description": campaign.description,
            "createdAt": campaign.createdAt
        ]
        db.collection("campaigns").document(campaign.id).setData(campaignMap, completion: completion)
    }
    
    // 22. Update campaign
    func updateCampaign(campaignId: String, badge: String, title: String, description: String, completion: @escaping (Error?) -> Void) {
        db.collection("campaigns").document(campaignId).updateData([
            "badge": badge,
            "title": title,
            "description": description
        ], completion: completion)
    }
    
    // 23. Delete campaign
    func deleteCampaign(campaignId: String, completion: @escaping (Error?) -> Void) {
        db.collection("campaigns").document(campaignId).delete(completion: completion)
    }
    
    // 24. Log user account activity
    func logUserActivity(userId: String, email: String, action: String, completion: @escaping (Error?) -> Void) {
        let logId = db.collection("user_logs").document().documentID
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        
        let logMap: [String: Any] = [
            "id": logId,
            "userId": userId,
            "email": email,
            "action": action,
            "timestamp": currentTime
        ]
        
        db.collection("user_logs").document(logId).setData(logMap, completion: completion)
    }
    
    // 25. Delete user data (document in users collection)
    func deleteUserData(userId: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(userId).delete(completion: completion)
    }

    // 25b. Delete user data and all associated records (rewards, feedbacks, orders, logs)
    func deleteUserFully(userId: String, adminId: String, adminEmail: String, completion: @escaping (Error?) -> Void) {
        let group = DispatchGroup()
        var lastError: Error?
        
        // 1. Delete user profile document
        group.enter()
        db.collection("users").document(userId).delete { error in
            if let error = error { lastError = error }
            group.leave()
        }
        
        // 2. Delete user's rewards
        group.enter()
        db.collection("userRewards").whereField("userId", isEqualTo: userId).getDocuments { [weak self] snapshot, error in
            guard let self = self else { group.leave(); return }
            if let error = error {
                lastError = error
                group.leave()
                return
            }
            
            let batch = self.db.batch()
            snapshot?.documents.forEach { doc in
                batch.deleteDocument(doc.reference)
            }
            batch.commit { error in
                if let error = error { lastError = error }
                group.leave()
            }
        }
        
        // 3. Delete user's feedbacks
        group.enter()
        db.collection("feedbacks").whereField("userId", isEqualTo: userId).getDocuments { [weak self] snapshot, error in
            guard let self = self else { group.leave(); return }
            if let error = error {
                lastError = error
                group.leave()
                return
            }
            
            let batch = self.db.batch()
            snapshot?.documents.forEach { doc in
                batch.deleteDocument(doc.reference)
            }
            batch.commit { error in
                if let error = error { lastError = error }
                group.leave()
            }
        }
        
        // 4. Delete user's orders
        group.enter()
        db.collection("orders").whereField("userId", isEqualTo: userId).getDocuments { [weak self] snapshot, error in
            guard let self = self else { group.leave(); return }
            if let error = error {
                lastError = error
                group.leave()
                return
            }
            
            let batch = self.db.batch()
            snapshot?.documents.forEach { doc in
                batch.deleteDocument(doc.reference)
            }
            batch.commit { error in
                if let error = error { lastError = error }
                group.leave()
            }
        }
        
        // 5. Write to admin/user logs
        group.enter()
        let logId = UUID().uuidString
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        let logMap: [String: Any] = [
            "id": logId,
            "userId": adminId,
            "email": adminEmail,
            "action": "USER_DELETED_BY_ADMIN",
            "targetUserId": userId,
            "timestamp": currentTime
        ]
        db.collection("user_logs").document(logId).setData(logMap) { error in
            if let error = error { lastError = error }
            group.leave()
        }
        
        group.notify(queue: .main) {
            completion(lastError)
        }
    }

    // 26. Create a user reward record
    func createUserReward(userId: String, userName: String, sourceType: String, title: String, description: String, expiryDuration: TimeInterval = 30 * 24 * 60 * 60, completion: @escaping (Error?) -> Void) {
        let rewardId = db.collection("userRewards").document().documentID
        let createdAt = Int64(Date().timeIntervalSince1970 * 1000)
        let expiresAt = createdAt + Int64(expiryDuration * 1000)
        
        let rewardMap: [String: Any] = [
            "rewardId": rewardId,
            "userId": userId,
            "userName": userName,
            "sourceType": sourceType,
            "rewardTitle": title,
            "rewardDescription": description,
            "createdAt": createdAt,
            "expiresAt": expiresAt,
            "used": false,
            "usedAt": NSNull(),
            "usedBy": NSNull(),
            "status": "active"
        ]
        
        db.collection("userRewards").document(rewardId).setData(rewardMap, completion: completion)
    }
    
    // 27. Observe rewards in real time for a user
    func observeUserRewards(userId: String, onChange: @escaping ([UserReward]) -> Void) -> ListenerRegistration {
        return db.collection("userRewards")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let rewards = documents.compactMap { doc -> UserReward? in
                    return self.parseUserReward(doc)
                }
                .sorted(by: { $0.createdAt > $1.createdAt })
                
                onChange(rewards)
            }
    }
    
    // 28. Get single reward details
    func getRewardDetails(rewardId: String, completion: @escaping (Result<UserReward, Error>) -> Void) {
        db.collection("userRewards").document(rewardId).getDocument { document, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let document = document, document.exists else {
                completion(.failure(NSError(domain: "FirestoreService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Hediye bulunamadı."])))
                return
            }
            
            if let reward = self.parseUserReward(document) {
                completion(.success(reward))
            } else {
                completion(.failure(NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Veri okuma hatası."])))
            }
        }
    }
    
    // 29. Redeem a reward
    func redeemReward(rewardId: String, adminId: String, completion: @escaping (Error?) -> Void) {
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        let rewardRef = db.collection("userRewards").document(rewardId)
        
        rewardRef.getDocument { [weak self] snapshot, error in
            if let error = error {
                completion(error)
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                completion(NSError(domain: "FirestoreService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Hediye bulunamadı."]))
                return
            }
            
            let userId = data["userId"] as? String ?? ""
            let rewardTitle = data["rewardTitle"] as? String ?? ""
            
            guard let self = self else {
                completion(NSError(domain: "FirestoreService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Internal state error."]))
                return
            }
            
            let batch = self.db.batch()
            
            // 1. Update reward status
            batch.updateData([
                "used": true,
                "status": "used",
                "usedAt": currentTime,
                "usedBy": adminId
            ], forDocument: rewardRef)
            
            // 2. Remove from legacy gifts in users collection
            if !userId.isEmpty && !rewardTitle.isEmpty {
                let userRef = self.db.collection("users").document(userId)
                batch.updateData([
                    "gifts": FieldValue.arrayRemove([rewardTitle])
                ], forDocument: userRef)
            }
            
            batch.commit(completion: completion)
        }
    }
    
    // 30. Observe all rewards for admin lists
    func observeAllRewards(onChange: @escaping ([UserReward]) -> Void) -> ListenerRegistration {
        return db.collection("userRewards")
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    onChange([])
                    return
                }
                
                let rewards = documents.compactMap { doc -> UserReward? in
                    return self.parseUserReward(doc)
                }
                .sorted(by: { $0.createdAt > $1.createdAt })
                
                onChange(rewards)
            }
    }
    
    // 31. Add admin gift to user (User profile update + Create user reward record)
    func addAdminGiftToUser(userId: String, userName: String, giftTitle: String, completion: @escaping (Error?) -> Void) {
        let userRef = db.collection("users").document(userId)
        userRef.updateData([
            "gifts": FieldValue.arrayUnion([giftTitle])
        ]) { [weak self] error in
            if let error = error {
                completion(error)
                return
            }
            
            self?.createUserReward(
                userId: userId,
                userName: userName,
                sourceType: "adminGift",
                title: giftTitle,
                description: "Yönetici tarafından tanımlanmış özel hediye.",
                completion: completion
            )
        }
    }
    
    // Private Helper: Parse DocumentSnapshot into UserReward
    private func parseUserReward(_ doc: DocumentSnapshot) -> UserReward? {
        guard let data = doc.data() else { return nil }
        
        let rewardId = data["rewardId"] as? String ?? doc.documentID
        let userId = data["userId"] as? String ?? ""
        let userName = data["userName"] as? String ?? ""
        let sourceType = data["sourceType"] as? String ?? "wheel"
        let rewardTitle = data["rewardTitle"] as? String ?? ""
        let rewardDescription = data["rewardDescription"] as? String ?? ""
        
        var createdAt: Int64 = 0
        if let num = data["createdAt"] as? NSNumber {
            createdAt = num.int64Value
        } else if let val = data["createdAt"] as? Int {
            createdAt = Int64(val)
        } else if let val = data["createdAt"] as? Int64 {
            createdAt = val
        } else if let ts = data["createdAt"] as? Timestamp {
            createdAt = Int64(ts.dateValue().timeIntervalSince1970 * 1000)
        }
        
        var expiresAt: Int64 = 0
        if let num = data["expiresAt"] as? NSNumber {
            expiresAt = num.int64Value
        } else if let val = data["expiresAt"] as? Int {
            expiresAt = Int64(val)
        } else if let val = data["expiresAt"] as? Int64 {
            expiresAt = val
        } else if let ts = data["expiresAt"] as? Timestamp {
            expiresAt = Int64(ts.dateValue().timeIntervalSince1970 * 1000)
        }
        
        let used = data["used"] as? Bool ?? false
        
        var usedAt: Int64? = nil
        if let num = data["usedAt"] as? NSNumber {
            usedAt = num.int64Value
        } else if let val = data["usedAt"] as? Int {
            usedAt = Int64(val)
        } else if let val = data["usedAt"] as? Int64 {
            usedAt = val
        } else if let ts = data["usedAt"] as? Timestamp {
            usedAt = Int64(ts.dateValue().timeIntervalSince1970 * 1000)
        }
        
        let usedBy = data["usedBy"] as? String
        let status = data["status"] as? String ?? "active"
        
        return UserReward(
            rewardId: rewardId,
            userId: userId,
            userName: userName,
            sourceType: sourceType,
            rewardTitle: rewardTitle,
            rewardDescription: rewardDescription,
            createdAt: createdAt,
            expiresAt: expiresAt,
            used: used,
            usedAt: usedAt,
            usedBy: usedBy,
            status: status
        )
    }
    
    // 32. Migrate old rewards to the new userRewards collection
    func migrateOldRewardsToNewSystem(userId: String, userName: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(userId).getDocument { [weak self] snapshot, error in
            if let error = error {
                completion(error)
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                completion(nil)
                return
            }
            
            var gifts = data["gifts"] as? [String] ?? []
            let wheelReward = data["wheelReward"] as? String ?? ""
            let boxReward = data["boxReward"] as? String ?? ""
            
            // Filter out point rewards, "Pas" and empty values
            gifts = gifts.filter { !$0.contains("Puan") && $0 != "Pas" && !$0.isEmpty }
            
            let isWheelRewardValid = !wheelReward.isEmpty && wheelReward != "Pas" && !wheelReward.contains("Puan")
            let isBoxRewardValid = !boxReward.isEmpty && !boxReward.contains("Puan")
            
            self?.db.collection("userRewards")
                .whereField("userId", isEqualTo: userId)
                .whereField("used", isEqualTo: false)
                .whereField("status", isEqualTo: "active")
                .getDocuments { rewardSnapshot, rewardError in
                    if let rewardError = rewardError {
                        completion(rewardError)
                        return
                    }
                    
                    // Count existing active unused rewards by title
                    var existingCounts: [String: Int] = [:]
                    if let documents = rewardSnapshot?.documents {
                        for doc in documents {
                            let rData = doc.data()
                            if let title = rData["rewardTitle"] as? String {
                                existingCounts[title] = (existingCounts[title] ?? 0) + 1
                            }
                        }
                    }
                    
                    // Count how many we need to migrate for each title
                    var giftsCounts: [String: Int] = [:]
                    for gift in gifts {
                        giftsCounts[gift] = (giftsCounts[gift] ?? 0) + 1
                    }
                    
                    let group = DispatchGroup()
                    
                    for (title, requiredCount) in giftsCounts {
                        let currentCount = existingCounts[title] ?? 0
                        if requiredCount > currentCount {
                            let missingCount = requiredCount - currentCount
                            for _ in 0..<missingCount {
                                group.enter()
                                // Determine source type, description and expiry duration
                                let sourceType: String
                                let description: String
                                let expiryDuration: TimeInterval
                                
                                if title == wheelReward {
                                    sourceType = "wheel"
                                    description = "Daha önce Şans Çarkı'dan kazanılmış hediye."
                                    expiryDuration = 24 * 60 * 60
                                } else if title == boxReward {
                                    sourceType = "mysteryBox"
                                    description = "Daha önce Gizemli Kutu'dan kazanılmış hediye."
                                    expiryDuration = 30 * 24 * 60 * 60
                                } else {
                                    sourceType = "adminGift"
                                    description = "Daha önce kazanılmış hediye."
                                    expiryDuration = 30 * 24 * 60 * 60
                                }
                                
                                self?.createUserReward(
                                    userId: userId,
                                    userName: userName,
                                    sourceType: sourceType,
                                    title: title,
                                    description: description,
                                    expiryDuration: expiryDuration,
                                    completion: { _ in group.leave() }
                                )
                            }
                        }
                    }
                    
                    group.notify(queue: .main) {
                        completion(nil)
                    }
                }
        }
    }
    
    // 35. Recreate missing user profile (Self-healing)
    func recreateUserDocument(userId: String, fullName: String, email: String, completion: @escaping (Error?) -> Void = { _ in }) {
        let lowercaseEmail = email.lowercased()
        let role = (lowercaseEmail == "eray.isik.08@outlook.com" || lowercaseEmail == "semihkaragoz22@icloud.com") ? "admin" : "user"
        let userMap: [String: Any] = [
            "uid": userId,
            "fullName": fullName,
            "email": email,
            "phoneNumber": "",
            "points": 50,
            "hasSpunWheel": false,
            "wheelReward": "",
            "role": role,
            "createdAt": Int64(Date().timeIntervalSince1970 * 1000)
        ]
        db.collection("users").document(userId).setData(userMap, completion: completion)
    }
    
    // 36. Claim 200 Points Coffee Reward
    func claimLoyaltyCoffeeReward(userId: String, userName: String, userEmail: String, completion: @escaping (Error?) -> Void) {
        let userRef = db.collection("users").document(userId)
        let rewardRef = db.collection("userRewards").document()
        let rewardId = rewardRef.documentID
        let createdAt = Int64(Date().timeIntervalSince1970 * 1000)
        let expiresAt = createdAt + Int64(30 * 24 * 60 * 60 * 1000) // 30 days
        
        let rewardMap: [String: Any] = [
            "rewardId": rewardId,
            "userId": userId,
            "userName": userName,
            "sourceType": "pointsReward",
            "rewardTitle": "Bedava Kahve (200 Puan)",
            "rewardDescription": "200 Puan sadakat kartı ödülüdür.",
            "createdAt": createdAt,
            "expiresAt": expiresAt,
            "used": false,
            "usedAt": NSNull(),
            "usedBy": NSNull(),
            "status": "pending"
        ]
        
        let batch = db.batch()
        batch.updateData(["points": 0], forDocument: userRef)
        batch.setData(rewardMap, forDocument: rewardRef)
        
        batch.commit { [weak self] error in
            if let error = error {
                completion(error)
                return
            }
            // Log activity
            self?.logUserActivity(userId: userId, email: userEmail, action: "200 Puan Kahve Ödülü Alındı") { _ in }
            completion(nil)
        }
    }
}


// Struct matching UserHomeData on Android for clean ViewModel bindings
struct UserHomeData: Equatable {
    var fullName: String = "Misafir"
    var points: Int = 0
    var hasSpunWheel: Boolean = false
    var wheelReward: String = ""
    var role: String = "user"
    var lastSpinTimestamp: Int64 = 0
    var gifts: [String] = []
    var lastBoxOpenTimestamp: Int64 = 0
    var boxReward: String = ""
}

// Swift Typealias for Kotlin Boolean
typealias Boolean = Bool
