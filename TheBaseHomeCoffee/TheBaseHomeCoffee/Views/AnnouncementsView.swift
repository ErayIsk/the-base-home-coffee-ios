import SwiftUI

struct AnnouncementsView: View {
    @ObservedObject var viewModel: HomeViewModel
    var onBack: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Glowing warm ambient gradient
            RadialGradient(
                colors: [Color(hex: "2D180F").opacity(0.35), .clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header (Navigation Bar)
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                            Text("Geri")
                                .font(.system(.body, design: .rounded))
                        }
                        .foregroundColor(Theme.primaryGold)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Theme.borderGold.opacity(0.4))
                        .cornerRadius(12)
                    }
                    
                    Spacer()
                    
                    Text("Duyurular")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    // Invisible spacer to balance the back button
                    Text("Geri")
                        .font(.system(.body, design: .rounded))
                        .opacity(0)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Theme.darkBackground.opacity(0.85))
                
                // Announcements List / Empty State
                if viewModel.announcements.isEmpty {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "bell.slash.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(Theme.goldGradient)
                            .padding(24)
                            .background(
                                Circle()
                                    .fill(Theme.cardBackground.opacity(0.6))
                                    .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1.5))
                            )
                        
                        Text("Henüz Duyuru Yok")
                            .font(.system(.title3, design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Yöneticilerimiz tarafından yayınlanan önemli duyurular, kampanyalar ve indirimler burada listelenecektir.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .lineSpacing(4)
                    }
                    .padding(.bottom, 60)
                    
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.announcements) { announcement in
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack(alignment: .top, spacing: 14) {
                                        Image(systemName: "megaphone.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Theme.darkBackground)
                                            .padding(10)
                                            .background(Theme.goldGradient)
                                            .clipShape(Circle())
                                            
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(announcement.title)
                                                .font(.system(.headline, design: .serif))
                                                .fontWeight(.bold)
                                                .foregroundColor(Theme.textPrimary)
                                                .fixedSize(horizontal: false, vertical: true)
                                            
                                            HStack(spacing: 8) {
                                                Text(formatTimestamp(announcement.createdAt))
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(Theme.primaryGold)
                                                
                                                if !viewModel.readAnnouncementIds.contains(announcement.id) {
                                                    Text("YENİ")
                                                        .font(.system(size: 8, weight: .black))
                                                        .foregroundColor(Theme.darkBackground)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(Theme.goldGradient)
                                                        .cornerRadius(4)
                                                }
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        if viewModel.userData.role == "admin" || viewModel.userData.role == "owner" {
                                            Button(action: {
                                                viewModel.deleteAnnouncement(id: announcement.id)
                                            }) {
                                                Image(systemName: "trash")
                                                    .font(.system(size: 14, weight: .bold))
                                                    .foregroundColor(Theme.accentRose)
                                                    .padding(8)
                                                    .background(Theme.darkBackground)
                                                    .clipShape(Circle())
                                            }
                                        }
                                    }
                                    
                                    Divider()
                                        .background(Theme.borderGold)
                                        .padding(.vertical, 4)
                                    
                                    Text(announcement.body)
                                        .font(.subheadline)
                                        .foregroundColor(Theme.textPrimary.opacity(0.9))
                                        .lineSpacing(5)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(18)
                                .background(Theme.cardBackground.opacity(0.65))
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Theme.borderGold.opacity(0.6), lineWidth: 1.5)
                                )
                                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .onDisappear {
                viewModel.markAllAnnouncementsAsRead()
            }
        }
    }
    
    // Turkish Date formatting helper
    private func formatTimestamp(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}

#Preview {
    let mockVM = HomeViewModel()
    mockVM.announcements = [
        Announcement(id: "1", title: "Kahve Festivali Başladı! ☕️", body: "Bugün tüm şubelerimizde ve ev paketlerinde seçili dünya kahveleri %25 indirimli. Hemen puanlarınızı kullanarak siparişinizi verin!", createdAt: Int64(Date().timeIntervalSince1970 * 1000), sent: true),
        Announcement(id: "2", title: "Yeni Şubemiz Açıldı! 🎉", body: "Sizlere daha yakın olabilmek için Kadıköy şubemizi hizmete açtık. Açılışa özel ilk kahveniz bizden hediye!", createdAt: Int64((Date().timeIntervalSince1970 - 86400) * 1000), sent: true)
    ]
    return AnnouncementsView(viewModel: mockVM, onBack: {})
}
