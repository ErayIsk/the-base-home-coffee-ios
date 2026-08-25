import Foundation
import FirebaseAuth
import FirebaseFirestore

class AuthService {
    static let shared = AuthService()
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    private init() {}
    
    func login(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        auth.signIn(withEmail: email, password: password) { [weak self] authResult, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let uid = authResult?.user.uid else {
                completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı doğrulanamadı. (UID null)"])))
                return
            }
            
            // Fetch profile data from Firestore
            self?.db.collection("users").document(uid).getDocument { document, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let document = document, document.exists, let data = document.data() else {
                    // If document doesn't exist in Firestore, construct a basic user object
                    let basicUser = User(uid: uid, fullName: "İsimsiz", email: email, phoneNumber: "", points: 0, role: "user")
                    completion(.success(basicUser))
                    return
                }
                
                let fullName = data["fullName"] as? String ?? "İsimsiz"
                let phoneNumber = data["phoneNumber"] as? String ?? ""
                let points = data["points"] as? Int ?? 0
                let role = data["role"] as? String ?? "user"
                
                let user = User(uid: uid, fullName: fullName, email: email, phoneNumber: phoneNumber, points: points, role: role)
                completion(.success(user))
            }
        }
    }
    
    func sendVerificationCode(phoneNumber: String, completion: @escaping (Result<String, Error>) -> Void) {
        PhoneAuthProvider.provider().verifyPhoneNumber(phoneNumber, uiDelegate: nil) { verificationID, error in
            if let error = error {
                completion(.failure(error))
            } else if let verificationID = verificationID {
                completion(.success(verificationID))
            } else {
                completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "SMS kodu gönderilirken bilinmeyen bir hata oluştu."])))
            }
        }
    }
    
    func register(email: String, password: String, fullName: String, completion: @escaping (Result<User, Error>) -> Void) {
        auth.createUser(withEmail: email, password: password) { [weak self] authResult, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let user = authResult?.user else {
                completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Kayıt işlemi başarısız oldu."])))
                return
            }
            
            let uid = user.uid
            
            // Create user profile in Firestore
            let newUser = User(uid: uid, fullName: fullName, email: email, phoneNumber: "", points: 50, role: "user")
            
            let userMap: [String: Any] = [
                "uid": uid,
                "fullName": fullName,
                "email": email,
                "phoneNumber": "",
                "points": 50, // Hoşgeldin Hediyesi 50 Puan!
                "hasSpunWheel": false,
                "wheelReward": "",
                "role": "user",
                "createdAt": Int64(Date().timeIntervalSince1970 * 1000)
            ]
            
            self?.db.collection("users").document(uid).setData(userMap) { dbError in
                if let dbError = dbError {
                    completion(.failure(dbError))
                } else {
                    completion(.success(newUser))
                }
            }
        }
    }
    
    func logout() {
        try? auth.signOut()
    }
    
    func getCurrentUser() -> User? {
        guard let firUser = auth.currentUser else { return nil }
        return User(
            uid: firUser.uid,
            fullName: firUser.displayName ?? "Bilinmeyen",
            email: firUser.email ?? "",
            phoneNumber: firUser.phoneNumber ?? "",
            points: 0,
            role: "user"
        )
    }
    
    func reauthenticate(password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = auth.currentUser, let email = user.email else {
            completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Aktif kullanıcı oturumu bulunamadı."])))
            return
        }
        
        let credential = EmailAuthProvider.credential(withEmail: email, password: password)
        user.reauthenticate(with: credential) { _, error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func changePassword(newPassword: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = auth.currentUser else {
            completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Aktif kullanıcı oturumu bulunamadı."])))
            return
        }
        
        user.updatePassword(to: newPassword) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func deleteAccount(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = auth.currentUser else {
            completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Aktif kullanıcı oturumu bulunamadı."])))
            return
        }
        
        user.delete { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func sendEmailVerification(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = auth.currentUser else {
            completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Aktif kullanıcı oturumu bulunamadı."])))
            return
        }
        user.sendEmailVerification { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func isEmailVerified() -> Bool {
        return auth.currentUser?.isEmailVerified ?? false
    }
    
    func reloadUser(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = auth.currentUser else {
            completion(.failure(NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Aktif kullanıcı oturumu bulunamadı."])))
            return
        }
        user.reload { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
}

