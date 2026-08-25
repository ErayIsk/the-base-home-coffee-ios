import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import AVFoundation

struct QrScannerView: View {
    var onBack: () -> Void
    
    @State private var scanStatus = ""
    @State private var isScanning = true
    @State private var scanSuccess = false
    @State private var cooldownRemainingMinutes = 0
    @State private var showCooldownAlert = false
    @State private var isLoading = false
    
    private let db = Firestore.firestore()
    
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
                endRadius: 500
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
                    
                    Text("Puan QR Okut")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground.opacity(0.8))
                
                if isLoading {
                    Spacer()
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                            .scaleEffect(1.5)
                        Text("QR Kod Doğrulanıyor...")
                            .foregroundColor(Theme.textSecondary)
                    }
                    Spacer()
                } else if scanSuccess {
                    Spacer()
                    VStack(spacing: 24) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Theme.primaryGold)
                            .shadow(color: Theme.primaryGold.opacity(0.3), radius: 8)
                        
                        Text("Tebrikler! 🎉")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Sadakat QR kodunu başarıyla okuttunuz. Hesabınıza 20 Puan tanımlandı.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        Button(action: onBack) {
                            Text("Ana Sayfaya Dön")
                                .font(.headline)
                                .foregroundColor(Theme.darkBackground)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Theme.goldGradient)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 16)
                    }
                    .padding(24)
                    .background(Theme.cardBackground.opacity(0.6))
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.borderGold, lineWidth: 1))
                    .padding(.horizontal, 24)
                    Spacer()
                } else if !scanStatus.isEmpty {
                    Spacer()
                    VStack(spacing: 24) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Theme.accentRose)
                        
                        Text("Tarama Başarısız")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text(scanStatus)
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        
                        Button(action: resetScanner) {
                            Text("Yeniden Dene")
                                .font(.headline)
                                .foregroundColor(Theme.darkBackground)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Theme.goldGradient)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 16)
                    }
                    .padding(24)
                    .background(Theme.cardBackground.opacity(0.6))
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.accentRose.opacity(0.5), lineWidth: 1))
                    .padding(.horizontal, 24)
                    Spacer()
                } else {
                    // Scanner view
                    VStack(spacing: 24) {
                        Text("Kafedeki 20 Puan QR kodunu taratın")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .padding(.top, 32)
                        
                        ZStack {
                            ScannerView { code in
                                handleScannedCode(code)
                            }
                            .frame(width: 280, height: 280)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Theme.borderGold, lineWidth: 3)
                            )
                            
                            Image(systemName: "viewfinder")
                                .font(.system(size: 320, weight: .ultraLight))
                                .foregroundColor(Theme.primaryGold.opacity(0.5))
                        }
                        .padding(.vertical, 12)
                        
                        Spacer()
                    }
                }
            }
        }
        .onAppear {
            resetScanner()
        }
        .alert(isPresented: $showCooldownAlert) {
            let hours = cooldownRemainingMinutes / 60
            let mins = cooldownRemainingMinutes % 60
            let timeString = hours > 0 
                ? "\(hours) saat \(mins) dakika"
                : "\(mins) dakika"
            
            return Alert(
                title: Text("Günlük Limit Aşıldı ⏳"),
                message: Text("Her kullanıcı bu QR kodu günde sadece bir defa okutabilir.\nYeni tarama için kalan süre: \(timeString)."),
                dismissButton: .default(Text("Tamam")) {
                    resetScanner()
                }
            )
        }
    }
    
    private func resetScanner() {
        scanStatus = ""
        isScanning = true
        scanSuccess = false
        isLoading = false
    }
    
    private func handleScannedCode(_ code: String) {
        guard isScanning else { return }
        
        if code != "BASE_COFFEE_20" {
            scanStatus = "Geçersiz QR Kod!\nLütfen doğru QR kodu okutunuz."
            return
        }
        
        guard let uid = Auth.auth().currentUser?.uid else {
            scanStatus = "Oturum bulunamadı. Lütfen tekrar giriş yapın."
            return
        }
        
        isScanning = false
        isLoading = true
        scanStatus = ""
        
        let userRef = db.collection("users").document(uid)
        userRef.getDocument { document, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.scanStatus = "Bağlantı hatası oluştu:\n\(error.localizedDescription)"
                }
                return
            }
            
            guard let document = document, document.exists, let data = document.data() else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.scanStatus = "Kullanıcı kaydı bulunamadı."
                }
                return
            }
            
            let lastScanTime = data["lastQrScanTime"] as? Int64 ?? 0
            let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
            
            // Cooldown of 24 hours (24 * 60 * 60 * 1000 ms)
            let cooldownMs = Int64(24 * 60 * 60 * 1000)
            
            if currentTime - lastScanTime < cooldownMs {
                let remainingMs = cooldownMs - (currentTime - lastScanTime)
                let remainingMinutes = remainingMs / (60 * 1000)
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.cooldownRemainingMinutes = Int(remainingMinutes)
                    self.showCooldownAlert = true
                }
            } else {
                let currentPoints = data["points"] as? Int ?? 0
                let newPoints = min(200, currentPoints + 20)
                
                userRef.updateData([
                    "points": newPoints,
                    "lastQrScanTime": currentTime
                ]) { err in
                    DispatchQueue.main.async {
                        self.isLoading = false
                        if let err = err {
                            self.scanStatus = "Puan eklenirken hata oluştu:\n\(err.localizedDescription)"
                        } else {
                            self.scanSuccess = true
                            
                            // Log user activity
                            let email = Auth.auth().currentUser?.email ?? ""
                            FirestoreService.shared.logUserActivity(userId: uid, email: email, action: "QR Okutma ile 20 Puan Kazandı") { _ in }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    QrScannerView(onBack: {})
}
