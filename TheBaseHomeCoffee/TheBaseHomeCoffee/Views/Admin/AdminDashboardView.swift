import SwiftUI

struct AdminDashboardView: View {
    var onBack: () -> Void
    var onNavigateToAddProduct: () -> Void
    var onNavigateToUserManagement: () -> Void
    var onNavigateToFeedbacks: () -> Void
    var onNavigateToNotification: () -> Void
    var onNavigateToCampaigns: () -> Void
    var onNavigateToQrRedemption: () -> Void
    var onNavigateToRewardsList: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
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
                    
                    Text("🛠 Yönetim Paneli")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Title
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Yönetici Kontrol Merkezi")
                                .font(.title2)
                                .fontWeight(.black)
                                .foregroundColor(Theme.textPrimary)
                            Text("The Base Home Coffee uygulamasının ürün, kullanıcı ve şikayet/öneri yönetimini buradan gerçekleştirebilirsiniz.")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        // Menu Grid Options
                        VStack(spacing: 16) {
                            // Option 1: Add Product
                            Button(action: onNavigateToAddProduct) {
                                HStack(spacing: 16) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Yeni Ürün Ekle")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Menüye yeni kahve veya tatlı çeşitleri ekleyin.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            // Option 2: User Management
                            Button(action: onNavigateToUserManagement) {
                                HStack(spacing: 16) {
                                    Image(systemName: "person.2.fill")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Kullanıcı Yönetimi")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Müşterilerin puanlarını ve yetki rollerini düzenleyin.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            // Option 3: Feedback tracker
                            Button(action: onNavigateToFeedbacks) {
                                HStack(spacing: 16) {
                                    Image(systemName: "envelope.fill")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Geri Bildirimler")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Müşteri şikayet, öneri ve teşekkürlerini takip edin.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            // Option 4: Push Broadcast Notification
                            Button(action: onNavigateToNotification) {
                                HStack(spacing: 16) {
                                    Image(systemName: "bell.badge.fill")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Push Bildirimi Gönder")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Tüm müşterilere anlık duyuru ve kampanya bildirimleri gönderin.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            // Option 5: Manage General Campaigns
                            Button(action: onNavigateToCampaigns) {
                                HStack(spacing: 16) {
                                    Image(systemName: "megaphone.fill")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Genel Kampanyaları Yönet")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Home sayfasında görünecek genel kampanyaları düzenleyin.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            // Option 6: QR Hediye Kullanımı
                            Button(action: onNavigateToQrRedemption) {
                                HStack(spacing: 16) {
                                    Image(systemName: "qrcode.viewfinder")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("QR ile Hediye Kullan")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Müşteri QR kodunu tarayarak hediye kullandırın.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                            
                            // Option 7: Ödül & Hediye Raporları
                            Button(action: onNavigateToRewardsList) {
                                HStack(spacing: 16) {
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.title)
                                        .foregroundColor(Theme.primaryGold)
                                        .frame(width: 48, height: 48)
                                        .background(Theme.darkBackground)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Ödül & Hediye Raporları")
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Tüm kazanılan ve kullanılan hediye kayıtlarını inceleyin.")
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Theme.textSecondary)
                                }
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer()
                    }
                }
            }
        }
    }
}

#Preview {
    AdminDashboardView(
        onBack: {},
        onNavigateToAddProduct: {},
        onNavigateToUserManagement: {},
        onNavigateToFeedbacks: {},
        onNavigateToNotification: {},
        onNavigateToCampaigns: {},
        onNavigateToQrRedemption: {},
        onNavigateToRewardsList: {}
    )
}
