import Foundation
import Combine

enum AuthState: Equatable {
    case idle
    case loading
    case success(User)
    case error(String)
}

class AuthViewModel: ObservableObject {
    @Published var uiState: AuthState = .idle
    
    private let authService = AuthService.shared
    
    func resetState() {
        uiState = .idle
    }
    
    func login(email: String, password: String) {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedEmail.isEmpty || trimmedPassword.isEmpty {
            uiState = .error("E-posta ve şifre boş bırakılamaz.")
            return
        }
        
        uiState = .loading
        
        authService.login(email: trimmedEmail, password: trimmedPassword) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let user):
                    if !(self?.authService.isEmailVerified() ?? false) {
                        self?.authService.sendEmailVerification { _ in }
                        self?.authService.logout()
                        self?.uiState = .error("E-posta adresiniz henüz doğrulanmamış. Lütfen e-postanıza gönderilen doğrulama linkine tıklayarak hesabınızı onaylayın. (Yeni link gönderildi)")
                    } else {
                        self?.uiState = .success(user)
                    }
                case .failure(let error):
                    self?.uiState = .error(error.localizedDescription)
                }
            }
        }
    }
    
    func register(email: String, password: String, confirmPassword: String, fullName: String) {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedConfirm = confirmPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedEmail.isEmpty || trimmedPassword.isEmpty || trimmedConfirm.isEmpty || trimmedName.isEmpty {
            uiState = .error("Lütfen tüm alanları doldurun.")
            return
        }
        
        let emailLowercase = trimmedEmail.lowercased()
        let allowed = emailLowercase.hasSuffix("@gmail.com") ||
            emailLowercase.hasSuffix("@outlook.com") ||
            emailLowercase.hasSuffix("@outlook.com.tr") ||
            emailLowercase.hasSuffix("@hotmail.com") ||
            emailLowercase.hasSuffix("@hotmail.com.tr") ||
            emailLowercase.hasSuffix("@icloud.com")
        
        if !allowed {
            uiState = .error("Yalnızca Gmail, Outlook, Hotmail veya iCloud e-posta adresleri ile kayıt olabilirsiniz.")
            return
        }
        
        if trimmedPassword.count < 6 {
            uiState = .error("Şifre en az 6 karakter olmalıdır.")
            return
        }
        
        if trimmedPassword != trimmedConfirm {
            uiState = .error("Şifreler birbiriyle uyuşmuyor.")
            return
        }
        
        uiState = .loading
        
        authService.register(
            email: trimmedEmail,
            password: trimmedPassword,
            fullName: trimmedName
        ) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.authService.sendEmailVerification { _ in }
                    self?.authService.logout()
                    self?.uiState = .error("Kayıt başarılı! E-posta adresinize bir doğrulama linki gönderildi. Lütfen e-postanızı onayladıktan sonra giriş yapın.")
                case .failure(let error):
                    self?.uiState = .error("Kayıt tamamlanamadı: \(error.localizedDescription)")
                }
            }
        }
    }
}
