import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    
    var onNavigateToProfile: () -> Void
    var onNavigateToMenu: () -> Void
    var onNavigateToWheel: () -> Void
    var onNavigateToWallet: () -> Void
    var onNavigateToFeedback: () -> Void
    var onNavigateToAdmin: () -> Void
    var onNavigateToQrScanner: () -> Void
    var onNavigateToAnnouncements: () -> Void
    var onNavigateToMysteryBox: () -> Void
    var onNavigateToUserRewards: () -> Void
    var onNavigateToNotifications: () -> Void
    
    @State private var feedbackToShow: Feedback? = nil
    @State private var isClaimingReward = false
    @State private var showClaimSuccess = false
    @State private var showClaimError = false
    @State private var claimErrorText = ""
    @State private var emailVerificationMessage = ""
    @State private var isSendingVerification = false
    @State private var isCheckingVerification = false
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Subtle glowing coffee tone
            RadialGradient(
                colors: [Color(hex: "2D180F").opacity(0.4), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 600
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Navigation Bar
                HStack {
                    Text("The Base Home Coffee")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    Button(action: onNavigateToNotifications) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.title2)
                                .foregroundColor(Theme.primaryGold)
                                .padding(6)
                                .background(Theme.cardBackground.opacity(0.6))
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1))
                            
                            let unreadCount = viewModel.notifications.filter { !$0.isRead }.count
                            if unreadCount > 0 {
                                Text("\(unreadCount)")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(4)
                                    .background(Color.red)
                                    .clipShape(Circle())
                                    .offset(x: 4, y: -4)
                            }
                        }
                    }
                    .padding(.trailing, 8)
                    
                    Button(action: onNavigateToProfile) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.title2)
                            .foregroundColor(Theme.primaryGold)
                            .padding(6)
                            .background(Theme.cardBackground.opacity(0.6))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1))
                    }
                }

                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground.opacity(0.8))
                
                ScrollView {
                    VStack(spacing: 24) {
                        if !viewModel.isEmailVerified {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(alignment: .center, spacing: 12) {
                                    Text("⚠️")
                                        .font(.title2)
                                    Text("E-posta adresiniz doğrulanmamış. Lütfen gelen kutunuzu kontrol edin.")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(Theme.textPrimary)
                                }
                                
                                if !emailVerificationMessage.isEmpty {
                                    Text(emailVerificationMessage)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(Theme.textSecondary)
                                }
                                
                                HStack(spacing: 12) {
                                    Spacer()
                                    Button(action: {
                                        isSendingVerification = true
                                        emailVerificationMessage = "Gönderiliyor..."
                                        viewModel.sendEmailVerification { result in
                                            isSendingVerification = false
                                            switch result {
                                            case .success:
                                                emailVerificationMessage = "Doğrulama e-postası başarıyla gönderildi. Lütfen kutunuzu kontrol edin."
                                            case .failure(let error):
                                                emailVerificationMessage = error.localizedDescription
                                            }
                                        }
                                    }) {
                                        Text("Tekrar Gönder")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(Theme.primaryGold)
                                    }
                                    .disabled(isSendingVerification)
                                    
                                    Button(action: {
                                        isCheckingVerification = true
                                        viewModel.checkEmailVerificationStatus { verified in
                                            isCheckingVerification = false
                                            if verified {
                                                emailVerificationMessage = ""
                                            } else {
                                                emailVerificationMessage = "E-postanız henüz doğrulanmamış."
                                            }
                                        }
                                    }) {
                                        HStack {
                                            if isCheckingVerification {
                                                ProgressView()
                                                    .progressViewStyle(CircularProgressViewStyle(tint: .black))
                                                    .scaleEffect(0.8)
                                            } else {
                                                Text("Kontrol Et")
                                                    .font(.system(size: 12, weight: .bold))
                                                    .foregroundColor(.black)
                                            }
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Theme.primaryGold)
                                        .cornerRadius(8)
                                    }
                                    .disabled(isCheckingVerification)
                                }
                            }
                            .padding(16)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.orange.opacity(0.3), lineWidth: 1.5))
                            .padding(.horizontal, 20)
                        }
                        
                        // User Profile Greeting
                        HStack(spacing: 16) {
                            Image(systemName: "cup.and.saucer.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(Theme.goldGradient)
                                .padding(12)
                                .background(Theme.cardBackground)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1.5))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Merhaba,")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                                Text("\(viewModel.userData.fullName)!")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.textPrimary)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        
                        // Loyalty points card (Loyalty Card)
                        VStack(spacing: 16) {
                            Text("Toplanan Puanınız")
                                .font(.subheadline)
                                .foregroundColor(Theme.textPrimary.opacity(0.8))
                            
                            Text("\(viewModel.userData.points) / 200 ☕")
                                .font(.system(size: 38, weight: .black, design: .rounded))
                                .foregroundStyle(Theme.goldGradient)
                            
                            Text("200 Puan yap, bedava kahveyi kap!")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                            
                            Button(action: onNavigateToQrScanner) {
                                HStack {
                                    Image(systemName: "qrcode.viewfinder")
                                    Text("QR Kod Okut (+20)")
                                        .fontWeight(.bold)
                                }
                                .font(.subheadline)
                                .foregroundColor(Theme.darkBackground)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Theme.goldGradient)
                                .cornerRadius(30)
                                .shadow(color: Theme.primaryGold.opacity(0.2), radius: 4, x: 0, y: 2)
                            }
                            .padding(.top, 4)
                            
                            if viewModel.userData.points >= 200 {
                                Button(action: claimCoffeeReward) {
                                    HStack {
                                        Image(systemName: "cup.and.saucer.fill")
                                        Text("ÖDÜLÜ KULLAN")
                                            .fontWeight(.bold)
                                    }
                                    .font(.subheadline)
                                    .foregroundColor(Theme.darkBackground)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity)
                                    .background(Theme.goldGradient)
                                    .cornerRadius(12)
                                    .shadow(color: Theme.primaryGold.opacity(0.3), radius: 6, x: 0, y: 3)
                                }
                                .padding(.top, 8)
                                .padding(.horizontal, 20)
                                .disabled(isClaimingReward)
                            }
                            
                            if isClaimingReward {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                                    .padding(.top, 4)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .frostedGlassCard()
                        .padding(.horizontal, 20)
                        
                        // Duyurular & Kampanyalar Section Card
                        Button(action: onNavigateToAnnouncements) {
                            HStack(spacing: 16) {
                                Image(systemName: "bell.badge.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(Theme.goldGradient)
                                    .padding(10)
                                    .background(Theme.darkBackground)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1))
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Duyurular & Kampanyalar")
                                        .font(.headline)
                                        .foregroundColor(Theme.textPrimary)
                                    
                                    if let latest = viewModel.announcements.first {
                                        Text(latest.title)
                                            .font(.subheadline)
                                            .foregroundColor(Theme.textSecondary)
                                            .lineLimit(1)
                                    } else {
                                        Text("Yeni duyuruları buradan takip edin.")
                                            .font(.subheadline)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                }
                                
                                Spacer()
                                
                                let unreadCount = viewModel.unreadAnnouncementsCount
                                if unreadCount > 0 {
                                    Text("\(unreadCount)")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundColor(Theme.darkBackground)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Theme.goldGradient)
                                        .clipShape(Capsule())
                                }
                                
                                Image(systemName: "chevron.right")
                                    .font(.footnote)
                                    .foregroundColor(Theme.textSecondary)
                            }
                            .padding()
                            .background(Theme.cardBackground.opacity(0.6))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        .padding(.horizontal, 20)
                        
                        // Mystery Box Banner Button
                        Button(action: onNavigateToMysteryBox) {
                            HStack(spacing: 16) {
                                Text("📦")
                                    .font(.system(size: 24))
                                    .padding(10)
                                    .background(Theme.darkBackground)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1))
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("GİZEMLİ KUTU")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(Theme.textPrimary)
                                    Text("Her Pazartesi sürpriz ödülünü kap!")
                                        .font(.subheadline)
                                        .foregroundColor(Theme.textSecondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.footnote)
                                    .foregroundColor(Theme.textSecondary)
                            }
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Theme.cardBackground.opacity(0.8), Color(hex: "2D180F").opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.primaryGold.opacity(0.3), lineWidth: 1.2))
                        }
                        .padding(.horizontal, 20)
                        
                        // Spin rewards (if spun within 24 hours)
                        let hasSpunWithin24h: Bool = {
                            let lastSpin = viewModel.userData.lastSpinTimestamp
                            let now = NetworkTimeService.shared.getTrustedTimeMs()
                            return now - lastSpin < 24 * 60 * 60 * 1000
                        }()
                        
                        if hasSpunWithin24h && viewModel.userData.hasSpunWheel && !viewModel.userData.wheelReward.isEmpty && viewModel.userData.wheelReward != "Pas" {
                            HStack(spacing: 16) {
                                Text("🎁")
                                    .font(.title)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Çark Hediyeniz")
                                        .font(.caption)
                                        .foregroundColor(Theme.darkBackground.opacity(0.7))
                                    Text(viewModel.userData.wheelReward)
                                        .font(.headline)
                                        .fontWeight(.heavy)
                                        .foregroundColor(Theme.darkBackground)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(Theme.goldGradient)
                            .cornerRadius(16)
                            .padding(.horizontal, 20)
                        }
                        
                        // Campaigns Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Genel Kampanyalar")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                                .padding(.horizontal, 20)
                            
                            if viewModel.campaigns.isEmpty {
                                Text("Şu anda aktif genel kampanya bulunmuyor.")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 8)
                            } else {
                                ForEach(viewModel.campaigns) { campaign in
                                    HStack(spacing: 16) {
                                        Text(campaign.badge)
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(Theme.darkBackground)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 8)
                                            .background(Theme.primaryGold)
                                            .cornerRadius(8)
                                            .frame(width: 70, height: 60)
                                            .multilineTextAlignment(.center)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(campaign.title)
                                                .font(.subheadline)
                                                .fontWeight(.bold)
                                                .foregroundColor(Theme.textPrimary)
                                            Text(campaign.description)
                                                .font(.caption)
                                                .foregroundColor(Theme.textSecondary)
                                                .lineLimit(2)
                                        }
                                        Spacer()
                                    }
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(16)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        
                        // Grid navigation buttons (Menu / Fortune Wheel)
                        HStack(spacing: 16) {
                            Button(action: onNavigateToMenu) {
                                Text("Menü")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Theme.cardBackground)
                                    .cornerRadius(16)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            Button(action: onNavigateToWheel) {
                                Text("Şans Çarkı")
                                    .font(.headline)
                                    .foregroundColor(Theme.darkBackground)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Theme.goldGradient)
                                    .cornerRadius(16)
                                    .shadow(color: Theme.primaryGold.opacity(0.2), radius: 6, x: 0, y: 3)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Secondary action buttons (Wallet, Feedback, Admin)
                        VStack(spacing: 12) {
                            Button(action: onNavigateToUserRewards) {
                                HStack {
                                    Text("🎫  Kazanılan Hediyelerim")
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.footnote)
                                }
                                .foregroundColor(Theme.textPrimary)
                                .padding()
                                .background(Theme.cardBackground.opacity(0.4))
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            Button(action: onNavigateToWallet) {
                                HStack {
                                    Text("🎁  Cüzdan ve Ödüllerim")
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.footnote)
                                }
                                .foregroundColor(Theme.textPrimary)
                                .padding()
                                .background(Theme.cardBackground.opacity(0.4))
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            Button(action: onNavigateToFeedback) {
                                HStack {
                                    Text("✍️  Şikayet & Öneri Kutusu")
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.footnote)
                                }
                                .foregroundColor(Theme.textPrimary)
                                .padding()
                                .background(Theme.cardBackground.opacity(0.4))
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // If user is Admin or Owner, show management button
                            if viewModel.userData.role == "admin" || viewModel.userData.role == "owner" {
                                Button(action: onNavigateToAdmin) {
                                    HStack {
                                        Text("🛠  Yönetim Paneline Giriş")
                                            .fontWeight(.bold)
                                        Spacer()
                                        Image(systemName: "slider.horizontal.3")
                                    }
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color(hex: "B71C1C").opacity(0.8))
                                    .cornerRadius(12)
                                    .shadow(color: Color(hex: "B71C1C").opacity(0.3), radius: 6, x: 0, y: 3)
                                }
                                .padding(.top, 8)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                    }
                }
            }
        }
        .onAppear {
            NetworkTimeService.shared.syncTime()
            if let firstUnread = viewModel.unreadFeedbackReplies.first(where: { $0.replySeenByUser == false || $0.replySeenByUser == nil }) {
                feedbackToShow = firstUnread
            }
        }
        .onChange(of: viewModel.unreadFeedbackReplies) { replies in
            if let firstUnread = replies.first(where: { $0.replySeenByUser == false || $0.replySeenByUser == nil }) {
                feedbackToShow = firstUnread
            }
        }
        .alert(item: $feedbackToShow) { feedback in
            Alert(
                title: Text("Yeni Yanıt"),
                message: Text("'\(feedback.subject)' konulu geri bildiriminize yanıt verildi.\nCevap: \(feedback.adminReply ?? "")"),
                dismissButton: .default(Text("Tamam")) {
                    viewModel.markFeedbackReplyAsSeen(feedbackId: feedback.id)
                }
            )
        }
        .alert(isPresented: $showClaimSuccess) {
            Alert(
                title: Text("Tebrikler! 🎉"),
                message: Text("Bedava kahve ödülünüz başarıyla tanımlandı ve kazanılan hediyelerim bölümüne eklendi. Puanınız sıfırlandı."),
                dismissButton: .default(Text("Harika"))
            )
        }
        .alert(isPresented: $showClaimError) {
            Alert(
                title: Text("Hata ❌"),
                message: Text(claimErrorText),
                dismissButton: .default(Text("Tamam"))
            )
        }
    }
    
    private func claimCoffeeReward() {
        isClaimingReward = true
        claimErrorText = ""
        
        viewModel.claimCoffeeReward { error in
            DispatchQueue.main.async {
                isClaimingReward = false
                if let error = error {
                    claimErrorText = error.localizedDescription
                    showClaimError = true
                } else {
                    showClaimSuccess = true
                }
            }
        }
    }
}

#Preview {
    HomeView(
        viewModel: HomeViewModel(),
        onNavigateToProfile: {},
        onNavigateToMenu: {},
        onNavigateToWheel: {},
        onNavigateToWallet: {},
        onNavigateToFeedback: {},
        onNavigateToAdmin: {},
        onNavigateToQrScanner: {},
        onNavigateToAnnouncements: {},
        onNavigateToMysteryBox: {},
        onNavigateToUserRewards: {},
        onNavigateToNotifications: {}
    )
}
