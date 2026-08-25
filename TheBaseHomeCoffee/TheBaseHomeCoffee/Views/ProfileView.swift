import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @ObservedObject var viewModel: HomeViewModel
    var onBack: () -> Void
    var onLogoutSuccess: () -> Void
    
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmNewPassword = ""
    
    @State private var isSubmitting = false
    @State private var errorMessage = ""
    @State private var successMessage = ""
    
    @State private var showDeleteAlert = false
    @State private var deleteConfirmPassword = ""
    @State private var showDeletePasswordPrompt = false
    @State private var isDeleting = false
    @State private var profileEmailMsg = ""
    @State private var isSendingProfileVer = false
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Glowing effect
            RadialGradient(
                colors: [Color(hex: "2D180F").opacity(0.4), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 600
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .fontWeight(.bold)
                            Text("Geri")
                        }
                        .foregroundColor(Theme.primaryGold)
                    }
                    
                    Spacer()
                    
                    Text("Profil & Ayarlar")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44) // Balance the back button
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground.opacity(0.8))
                
                ScrollView {
                    VStack(spacing: 24) {
                        // User Profile Info Card
                        VStack(spacing: 16) {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 80))
                                .foregroundStyle(Theme.goldGradient)
                                .padding(.bottom, 4)
                            
                            Text(viewModel.userData.fullName)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.textPrimary)
                            
                            HStack(spacing: 6) {
                                Text(Auth.auth().currentUser?.email ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                                Text(viewModel.isEmailVerified ? "✅" : "⚠️")
                                    .font(.subheadline)
                            }
                            
                            Text(viewModel.isEmailVerified ? "Doğrulanmış Hesap" : "Doğrulanmamış Hesap")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(viewModel.isEmailVerified ? Color(hex: "81C784") : Color(hex: "FFB74D"))
                            
                            HStack(spacing: 20) {
                                VStack {
                                    Text("\(viewModel.userData.points)")
                                        .font(.headline)
                                        .foregroundColor(Theme.primaryGold)
                                    Text("Puan")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                }
                                
                                Divider()
                                    .frame(height: 30)
                                    .background(Theme.borderGold)
                                
                                VStack {
                                    Text(viewModel.userData.role.uppercased())
                                        .font(.headline)
                                        .foregroundColor(Theme.primaryGold)
                                    Text("Rol")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                }
                            }
                            .padding(.horizontal)
                            
                            if !viewModel.isEmailVerified {
                                VStack(spacing: 6) {
                                    Button(action: {
                                        isSendingProfileVer = true
                                        profileEmailMsg = "Gönderiliyor..."
                                        viewModel.sendEmailVerification { result in
                                            isSendingProfileVer = false
                                            switch result {
                                            case .success:
                                                profileEmailMsg = "Doğrulama e-postası gönderildi."
                                            case .failure(let error):
                                                profileEmailMsg = error.localizedDescription
                                            }
                                        }
                                    }) {
                                        Text("Doğrulama E-postası Gönder")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.black)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(Theme.primaryGold)
                                            .cornerRadius(8)
                                    }
                                    .disabled(isSendingProfileVer)
                                    
                                    if !profileEmailMsg.isEmpty {
                                        Text(profileEmailMsg)
                                            .font(.system(size: 11))
                                            .foregroundColor(Theme.textPrimary)
                                    }
                                }
                                .padding(.top, 12)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .frostedGlassCard()
                        
                        // Password Change Card
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Şifre Değiştir")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            VStack(spacing: 12) {
                                SecureField("Mevcut Şifre", text: $currentPassword)
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                                
                                SecureField("Yeni Şifre (En az 6 karakter)", text: $newPassword)
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                                
                                SecureField("Yeni Şifre Tekrar", text: $confirmNewPassword)
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            if !errorMessage.isEmpty {
                                Text(errorMessage)
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                            
                            if !successMessage.isEmpty {
                                Text(successMessage)
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            
                            Button(action: changePassword) {
                                HStack {
                                    if isSubmitting {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.darkBackground))
                                            .padding(.trailing, 8)
                                    }
                                    Text(isSubmitting ? "Güncelleniyor..." : "Şifreyi Güncelle")
                                        .fontWeight(.bold)
                                }
                                .font(.subheadline)
                                .foregroundColor(Theme.darkBackground)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Theme.goldGradient)
                                .cornerRadius(12)
                            }
                            .disabled(isSubmitting)
                        }
                        .padding()
                        .background(Theme.cardBackground.opacity(0.4))
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                        
                        // Danger Zone / Account Deletion Card
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Tehlikeli Bölge")
                                .font(.headline)
                                .foregroundColor(.red)
                            
                            Text("Hesabınızı silmek, topladığınız puanlar da dahil olmak üzere tüm kullanıcı verilerinizi kalıcı olarak silecektir. Bu işlem geri alınamaz.")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                                .lineSpacing(4)
                            
                            Button(action: {
                                showDeleteAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Hesabımı Kalıcı Olarak Sil")
                                        .fontWeight(.bold)
                                }
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.red.opacity(0.8))
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(Theme.cardBackground.opacity(0.4))
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.red.opacity(0.3), lineWidth: 1.5))
                        
                        // Log out Button at the bottom
                        Button(action: {
                            viewModel.logout()
                            onLogoutSuccess()
                        }) {
                            Text("Güvenli Çıkış Yap")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.primaryGold)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                        }
                        .padding(.bottom, 32)
                    }
                    .padding(20)
                }
            }
            
            // Delete Account Password Verification Sheet / Overlay
            if showDeletePasswordPrompt {
                ZStack {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Text("⚠️")
                            .font(.system(size: 50))
                        
                        Text("Hesabı Silmek İçin Şifre Doğrulama")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                            .multilineTextAlignment(.center)
                        
                        Text("Güvenliğiniz için lütfen mevcut şifrenizi girerek işlemi doğrulayın.")
                            .font(.caption)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        SecureField("Şifreniz", text: $deleteConfirmPassword)
                            .padding()
                            .background(Theme.cardBackground)
                            .cornerRadius(12)
                            .foregroundColor(Theme.textPrimary)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            .padding(.horizontal)
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal)
                        }
                        
                        HStack(spacing: 12) {
                            Button(action: {
                                showDeletePasswordPrompt = false
                                deleteConfirmPassword = ""
                                errorMessage = ""
                            }) {
                                Text("Vazgeç")
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.textPrimary)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Theme.cardBackground)
                                    .cornerRadius(10)
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            Button(action: deleteAccount) {
                                HStack {
                                    if isDeleting {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .padding(.trailing, 8)
                                    }
                                    Text(isDeleting ? "Siliniyor..." : "Kalıcı Olarak Sil")
                                        .fontWeight(.bold)
                                }
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.red)
                                .cornerRadius(10)
                            }
                            .disabled(isDeleting || deleteConfirmPassword.isEmpty)
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                    }
                    .padding(24)
                    .background(Theme.cardBackground)
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.borderGold, lineWidth: 1.5))
                    .padding(24)
                }
            }
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Hesabınızı Silmek İstediğinizden Emin Misiniz?"),
                message: Text("Bu işlem geri alınamaz ve tüm puanlarınız, ödülleriniz kaybolacaktır."),
                primaryButton: .destructive(Text("Evet, Sil")) {
                    showDeletePasswordPrompt = true
                },
                secondaryButton: .cancel(Text("Vazgeç"))
            )
        }
    }
    
    private func changePassword() {
        let trimmedCurrent = currentPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNew = newPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedConfirm = confirmNewPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedCurrent.isEmpty || trimmedNew.isEmpty || trimmedConfirm.isEmpty {
            errorMessage = "Lütfen tüm şifre alanlarını doldurun."
            successMessage = ""
            return
        }
        
        if trimmedNew.count < 6 {
            errorMessage = "Yeni şifre en az 6 karakter olmalıdır."
            successMessage = ""
            return
        }
        
        if trimmedNew != trimmedConfirm {
            errorMessage = "Yeni şifreler birbiriyle uyuşmuyor."
            successMessage = ""
            return
        }
        
        isSubmitting = true
        errorMessage = ""
        successMessage = ""
        
        viewModel.changePassword(currentPassword: trimmedCurrent, newPassword: trimmedNew) { result in
            DispatchQueue.main.async {
                isSubmitting = false
                switch result {
                case .success:
                    successMessage = "Şifreniz başarıyla değiştirildi."
                    currentPassword = ""
                    newPassword = ""
                    confirmNewPassword = ""
                case .failure(let error):
                    errorMessage = "Hata: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func deleteAccount() {
        let trimmedPassword = deleteConfirmPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedPassword.isEmpty {
            errorMessage = "Şifrenizi girmelisiniz."
            return
        }
        
        isDeleting = true
        errorMessage = ""
        
        viewModel.deleteAccount(currentPassword: trimmedPassword) { result in
            DispatchQueue.main.async {
                isDeleting = false
                switch result {
                case .success:
                    showDeletePasswordPrompt = false
                    onLogoutSuccess()
                case .failure(let error):
                    errorMessage = "Hata: \(error.localizedDescription)"
                }
            }
        }
    }
}
