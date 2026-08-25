import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import CoreImage.CIFilterBuiltins

struct UserRewardsView: View {
    @ObservedObject var viewModel: HomeViewModel
    var onBack: () -> Void
    
    @State private var rewards: [UserReward] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var selectedReward: UserReward? = nil
    @State private var listener: ListenerRegistration?
    
    private let db = Firestore.firestore()
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Soft coffee glow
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
                    
                    Text("Hediyelerim & Ödüllerim")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground.opacity(0.8))
                
                if isLoading && displayRewards.isEmpty {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                        .scaleEffect(1.5)
                    Spacer()
                } else if !errorMessage.isEmpty {
                    Spacer()
                    Text("Ödüller yüklenirken hata oluştu:\n\(errorMessage)")
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else {
                    let activeUnusedRewards = displayRewards
                    
                    if activeUnusedRewards.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "gift.fill")
                                .font(.system(size: 64))
                                .foregroundColor(Theme.textSecondary.opacity(0.3))
                            
                            Text("Aktif Hediyeniz Bulunmuyor")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            Text("Şans çarkını çevirerek veya gizemli kutuyu açarak sürpriz hediyeler kazanabilirsiniz!")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(activeUnusedRewards) { reward in
                                    RewardCardView(reward: reward) {
                                        selectedReward = reward
                                    }
                                }
                            }
                            .padding(.vertical, 16)
                        }
                    }
                }
            }
        }
        .onAppear {
            observeRewards()
        }
        .onDisappear {
            listener?.remove()
        }
        .sheet(item: $selectedReward) { reward in
            RewardQrSheet(reward: reward)
        }
    }
    
    private var displayRewards: [UserReward] {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return rewards.sorted { r1, r2 in
            let r1Active = !r1.used && (r1.status == "pending" || r1.status == "active") && r1.expiresAt > now
            let r2Active = !r2.used && (r2.status == "pending" || r2.status == "active") && r2.expiresAt > now
            if r1Active == r2Active {
                return r1.createdAt > r2.createdAt
            }
            return r1Active && !r2Active
        }
    }
    
    private func observeRewards() {
        guard let uid = Auth.auth().currentUser?.uid else {
            errorMessage = "Kullanıcı oturumu bulunamadı."
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        // Safety timeout to prevent permanent loading spinner in case of listener failure
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if self.isLoading {
                self.isLoading = false
            }
        }
        
        listener?.remove()
        listener = FirestoreService.shared.observeUserRewards(userId: uid) { updatedRewards in
            DispatchQueue.main.async {
                self.isLoading = false
                self.rewards = updatedRewards
            }
        }
    }
}

struct RewardCardView: View {
    let reward: UserReward
    var onTap: () -> Void
    
    var isExpired: Bool {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return reward.expiresAt < now
    }
    
    var isUsed: Bool {
        return reward.used || reward.status == "used"
    }
    
    var isCancelled: Bool {
        return reward.status == "cancelled"
    }
    
    var isInactive: Bool {
        return isUsed || isCancelled || isExpired
    }
    
    var body: some View {
        Button(action: {
            if !isInactive {
                onTap()
            }
        }) {
            HStack(spacing: 16) {
                // Icon matching source type
                Text(sourceEmoji(reward.sourceType))
                    .font(.system(size: 32))
                    .padding(10)
                    .background(Theme.darkBackground)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(isInactive ? Color.gray : Theme.borderGold, lineWidth: 1))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(reward.rewardTitle)
                        .font(.headline)
                        .bold()
                        .foregroundColor(isInactive ? Theme.textSecondary : Theme.textPrimary)
                    
                    Text(reward.rewardDescription)
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                    
                    Text("Son Kullanım: \(formatDate(reward.expiresAt, sourceType: reward.sourceType))")
                        .font(.system(size: 10))
                        .foregroundColor(isInactive ? .gray : Theme.secondaryGold)
                        .padding(.top, 2)
                }
                
                Spacer()
                
                if isUsed {
                    Text("Kullanıldı")
                        .font(.caption2)
                        .fontWeight(.black)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .cornerRadius(6)
                } else if isCancelled {
                    Text("İptal Edildi")
                        .font(.caption2)
                        .fontWeight(.black)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.15))
                        .foregroundColor(.red)
                        .cornerRadius(6)
                } else if isExpired {
                    Text("Süresi Doldu")
                        .font(.caption2)
                        .fontWeight(.black)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.15))
                        .foregroundColor(.gray)
                        .cornerRadius(6)
                } else {
                    Image(systemName: "qrcode")
                        .font(.title2)
                        .foregroundColor(Theme.primaryGold)
                        .padding(8)
                        .background(Theme.darkBackground.opacity(0.5))
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold.opacity(0.5), lineWidth: 1))
                }
            }
            .padding()
            .background(Theme.cardBackground.opacity(isInactive ? 0.3 : 0.6))
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(isInactive ? Color.gray.opacity(0.3) : Theme.borderGold, lineWidth: 1))
            .padding(.horizontal, 20)
        }
        .disabled(isInactive)
    }
    
    private func sourceEmoji(_ type: String) -> String {
        switch type {
        case "wheel": return "🎡"
        case "mysteryBox": return "📦"
        case "adminGift": return "🎁"
        case "pointsReward": return "☕"
        default: return "✉️"
        }
    }
    
    private func formatDate(_ timestamp: Int64, sourceType: String) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        if sourceType == "wheel" {
            formatter.dateFormat = "dd.MM.yyyy HH:mm"
        } else {
            formatter.dateFormat = "dd.MM.yyyy"
        }
        return formatter.string(from: date)
    }
}

struct RewardQrSheet: View {
    let reward: UserReward
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Theme.darkBackground
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Pull bar
                Capsule()
                    .fill(Theme.textSecondary.opacity(0.3))
                    .frame(width: 40, height: 6)
                    .padding(.top, 12)
                
                Text(reward.rewardTitle)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                
                Text("Kasiyere veya yöneticiye aşağıdaki QR kodu okutarak hediyenizi kullanabilirsiniz.")
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                // QR Code Display
                VStack {
                    if let qrImage = generateQRCode(from: reward.rewardId) {
                        Image(uiImage: qrImage)
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .padding(16)
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: Theme.primaryGold.opacity(0.3), radius: 10)
                    } else {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.red)
                    }
                }
                .padding(.vertical, 8)
                
                VStack(spacing: 6) {
                    Text("Hediye ID: \(reward.rewardId)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Theme.textSecondary.opacity(0.6))
                    
                    Text("Son Kullanım: \(formatDate(reward.expiresAt))")
                        .font(.caption)
                        .foregroundColor(Theme.secondaryGold)
                }
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Text("KAPAT")
                        .font(.headline)
                        .bold()
                        .foregroundColor(Theme.darkBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.goldGradient)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 24)
            }
        }
    }
    
    private func generateQRCode(from string: String) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        
        filter.message = Data(string.utf8)
        
        if let outputImage = filter.outputImage {
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            let scaledCIImage = outputImage.transformed(by: transform)
            
            if let cgimg = context.createCGImage(scaledCIImage, from: scaledCIImage.extent) {
                return UIImage(cgImage: cgimg)
            }
        }
        return nil
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
}
