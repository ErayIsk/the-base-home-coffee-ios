import SwiftUI

struct NotificationHistoryView: View {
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
                    
                    Text("Bildirimlerim")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    // Invisible spacer to balance
                    Text("Geri")
                        .font(.system(.body, design: .rounded))
                        .opacity(0)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Theme.darkBackground.opacity(0.85))
                
                // Notifications List / Empty State
                if viewModel.notifications.isEmpty {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(Theme.goldGradient)
                            .padding(24)
                            .background(
                                Circle()
                                    .fill(Theme.cardBackground.opacity(0.6))
                                    .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1.5))
                            )
                        
                        Text("Yayınlanan Bildirim Yok")
                            .font(.system(.title3, design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Burada size gönderilen özel kampanya, duyuru ve geri bildirim yanıtları listelenecektir.")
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
                            ForEach(viewModel.notifications) { notification in
                                Button(action: {
                                    handleNotificationTap(notification)
                                }) {
                                    VStack(alignment: .leading, spacing: 12) {
                                        HStack(alignment: .top, spacing: 14) {
                                            // Icon depending on type
                                            Image(systemName: systemIconName(for: notification.type))
                                                .font(.system(size: 18))
                                                .foregroundColor(Theme.darkBackground)
                                                .padding(10)
                                                .background(Theme.goldGradient)
                                                .clipShape(Circle())
                                                
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(notification.title)
                                                    .font(.system(.headline, design: .serif))
                                                    .fontWeight(.bold)
                                                    .foregroundColor(Theme.textPrimary)
                                                    .multilineTextAlignment(.leading)
                                                    .fixedSize(horizontal: false, vertical: true)
                                                
                                                HStack(spacing: 8) {
                                                    Text(notification.timeFormatted)
                                                        .font(.caption)
                                                        .fontWeight(.semibold)
                                                        .foregroundColor(Theme.primaryGold)
                                                    
                                                    if !notification.isRead {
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
                                            
                                            // Indicator for unread
                                            if !notification.isRead {
                                                Circle()
                                                    .fill(Theme.primaryGold)
                                                    .frame(width: 8, height: 8)
                                                    .padding(.top, 6)
                                            }
                                        }
                                        
                                        Divider()
                                            .background(Theme.borderGold)
                                            .padding(.vertical, 4)
                                        
                                        Text(notification.body)
                                            .font(.subheadline)
                                            .foregroundColor(Theme.textPrimary.opacity(0.9))
                                            .lineSpacing(5)
                                            .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(18)
                                    .background(notification.isRead ? Theme.cardBackground.opacity(0.4) : Theme.cardBackground.opacity(0.7))
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(notification.isRead ? Theme.borderGold.opacity(0.3) : Theme.borderGold.opacity(0.7), lineWidth: 1.5)
                                    )
                                    .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 3)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
    }
    
    private func systemIconName(for type: String) -> String {
        switch type {
        case "feedback":
            return "bubble.left.and.bubble.right.fill"
        case "announcement", "general":
            return "megaphone.fill"
        case "chat":
            return "message.fill"
        default:
            return "bell.fill"
        }
    }
    
    private func handleNotificationTap(_ notification: NotificationItem) {
        // Mark as read in db
        if !notification.isRead {
            viewModel.markNotificationAsRead(notificationId: notification.id)
        }
        
        // Use deep link routing manager to redirect to corresponding screens
        PushNotificationManager.shared.handleNotificationClick(type: notification.type)
    }
}

#Preview {
    let mockVM = HomeViewModel()
    mockVM.notifications = [
        NotificationItem(id: "1", userId: "u1", title: "Geri Bildirim Yanıtı", body: "Konu ile ilgili şikayetiniz incelendi ve gerekli düzenlemeler yapıldı. Teşekkürler!", type: "feedback", isRead: false, createdAt: Int64(Date().timeIntervalSince1970 * 1000)),
        NotificationItem(id: "2", userId: "u1", title: "Özel İndirim Tanımlandı", body: "Sadece size özel hazırlanan %20 indirim kuponunuz cüzdanınıza eklendi.", type: "general", isRead: true, createdAt: Int64((Date().timeIntervalSince1970 - 7200) * 1000))
    ]
    return NotificationHistoryView(viewModel: mockVM, onBack: {})
}
