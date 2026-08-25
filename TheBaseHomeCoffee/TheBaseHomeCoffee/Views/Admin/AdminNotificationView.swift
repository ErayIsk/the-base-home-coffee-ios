import SwiftUI
import FirebaseAuth

struct AdminNotificationView: View {
    var onBack: () -> Void
    
    @State private var title: String = ""
    @State private var message: String = ""
    @State private var targetType: String = "all" // "all", "single", "selected", "group"
    @State private var targetGroup: String = "user" // "user", "admin", "owner"
    @State private var selectedUserIds = Set<String>()
    @State private var singleSelectedUserId: String = ""
    @State private var targetUserSearchQuery: String = ""
    
    @State private var usersList: [User] = []
    @State private var isSending: Bool = false
    @State private var alertMessage: String = ""
    @State private var showAlert: Bool = false
    @State private var showSuccess: Bool = false
    
    private let firestoreService = FirestoreService.shared
    
    private var filteredUsers: [User] {
        if targetUserSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return usersList
        }
        return usersList.filter {
            $0.fullName.localizedCaseInsensitiveContains(targetUserSearchQuery) ||
            $0.email.localizedCaseInsensitiveContains(targetUserSearchQuery)
        }
    }
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Subtle glowing coffee radial gradient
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
                    
                    Text("🔔 Bildirim Merkezi")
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
                        // Title / Description
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Push Bildirimi Gönder")
                                .font(.title2)
                                .fontWeight(.black)
                                .foregroundColor(Theme.textPrimary)
                            
                            Text("Seçilen hedef kitleye anlık push bildirimleri ve in-app bildirim geçmişi kaydı gönderin.")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                                .lineSpacing(4)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        // Input fields
                        VStack(alignment: .leading, spacing: 16) {
                            // Title input
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Bildirim Başlığı")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.primaryGold)
                                
                                TextField("Örn: Taze Çekirdekler Geldi! ☕", text: $title)
                                    .padding()
                                    .background(Theme.darkBackground)
                                    .foregroundColor(Theme.textPrimary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Theme.borderGold, lineWidth: 1.5)
                                    )
                            }
                            
                            // Message input
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Bildirim İçeriği")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.primaryGold)
                                
                                TextEditor(text: $message)
                                    .frame(height: 100)
                                    .padding(8)
                                    .background(Theme.darkBackground)
                                    .foregroundColor(Theme.textPrimary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Theme.borderGold, lineWidth: 1.5)
                                    )
                                    .scrollContentBackground(.hidden)
                            }
                        }
                        .padding()
                        .frostedGlassCard()
                        .padding(.horizontal, 20)
                        
                        // Targeting Options
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Hedef Kitle")
                                .font(.headline)
                                .foregroundColor(Theme.primaryGold)
                            
                            Picker("Hedef", selection: $targetType) {
                                Text("Herkes").tag("all")
                                Text("Tek Kişi").tag("single")
                                Text("Seçililer").tag("selected")
                                Text("Grup").tag("group")
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            
                            // Target options details view
                            if targetType == "group" {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Grup Seçimi")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                    
                                    Picker("Grup", selection: $targetGroup) {
                                        Text("Müşteriler").tag("user")
                                        Text("Yöneticiler").tag("admin")
                                        Text("Sahipler").tag("owner")
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                }
                                .padding(.top, 8)
                            } else if targetType == "single" {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Kullanıcı Ara & Seç")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                    
                                    TextField("İsim veya E-posta ara...", text: $targetUserSearchQuery)
                                        .padding(12)
                                        .background(Theme.darkBackground)
                                        .foregroundColor(Theme.textPrimary)
                                        .cornerRadius(8)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Theme.borderGold.opacity(0.5), lineWidth: 1)
                                        )
                                    
                                    ScrollView {
                                        LazyVStack(spacing: 8) {
                                            ForEach(filteredUsers) { user in
                                                Button(action: {
                                                    singleSelectedUserId = user.uid
                                                }) {
                                                    HStack {
                                                        VStack(alignment: .leading, spacing: 2) {
                                                            Text(user.fullName)
                                                                .foregroundColor(Theme.textPrimary)
                                                                .font(.subheadline)
                                                                .fontWeight(.bold)
                                                            Text(user.email)
                                                                .foregroundColor(Theme.textSecondary)
                                                                .font(.caption)
                                                        }
                                                        Spacer()
                                                        if singleSelectedUserId == user.uid {
                                                            Image(systemName: "checkmark.circle.fill")
                                                                .foregroundColor(Theme.primaryGold)
                                                        }
                                                    }
                                                    .padding(8)
                                                    .background(singleSelectedUserId == user.uid ? Theme.borderGold.opacity(0.3) : Color.clear)
                                                    .cornerRadius(8)
                                                }
                                            }
                                        }
                                    }
                                    .frame(height: 150)
                                }
                                .padding(.top, 8)
                            } else if targetType == "selected" {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Kullanıcıları Seç (Birden Fazla)")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                    
                                    TextField("İsim veya E-posta ara...", text: $targetUserSearchQuery)
                                        .padding(12)
                                        .background(Theme.darkBackground)
                                        .foregroundColor(Theme.textPrimary)
                                        .cornerRadius(8)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Theme.borderGold.opacity(0.5), lineWidth: 1)
                                        )
                                    
                                    ScrollView {
                                        LazyVStack(spacing: 8) {
                                            ForEach(filteredUsers) { user in
                                                Button(action: {
                                                    if selectedUserIds.contains(user.uid) {
                                                        selectedUserIds.remove(user.uid)
                                                    } else {
                                                        selectedUserIds.insert(user.uid)
                                                    }
                                                }) {
                                                    HStack {
                                                        VStack(alignment: .leading, spacing: 2) {
                                                            Text(user.fullName)
                                                                .foregroundColor(Theme.textPrimary)
                                                                .font(.subheadline)
                                                                .fontWeight(.bold)
                                                            Text(user.email)
                                                                .foregroundColor(Theme.textSecondary)
                                                                .font(.caption)
                                                        }
                                                        Spacer()
                                                        Image(systemName: selectedUserIds.contains(user.uid) ? "checkmark.square.fill" : "square")
                                                            .foregroundColor(Theme.primaryGold)
                                                    }
                                                    .padding(8)
                                                    .background(selectedUserIds.contains(user.uid) ? Theme.borderGold.opacity(0.3) : Color.clear)
                                                    .cornerRadius(8)
                                                }
                                            }
                                        }
                                    }
                                    .frame(height: 150)
                                }
                                .padding(.top, 8)
                            }
                        }
                        .padding()
                        .frostedGlassCard()
                        .padding(.horizontal, 20)
                        
                        // Send Button
                        Button(action: sendNotification) {
                            HStack {
                                if isSending {
                                    ProgressView()
                                        .tint(Theme.darkBackground)
                                        .padding(.trailing, 8)
                                } else {
                                    Image(systemName: "paperplane.fill")
                                }
                                
                                Text(isSending ? "İstek İletiliyor..." : "Bildirimi Gönder")
                                    .fontWeight(.bold)
                            }
                            .font(.headline)
                            .foregroundColor(Theme.darkBackground)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Theme.goldGradient)
                            .cornerRadius(16)
                            .shadow(color: Theme.primaryGold.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(isSending)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        Spacer()
                    }
                }
            }
            
            // Success Overlay
            if showSuccess {
                ZStack {
                    Color.black.opacity(0.8)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 16) {
                        Image(systemName: "paperplane.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(Theme.primaryGold)
                        
                        Text("Bildirim Gönderiliyor")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Bildirim talebi başarıyla oluşturuldu. Sunucu tarafında işlenip hedef kullanıcılara push ulaştırılacaktır.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 24)
                        
                        Button(action: {
                            showSuccess = false
                            title = ""
                            message = ""
                            selectedUserIds.removeAll()
                            singleSelectedUserId = ""
                        }) {
                            Text("Tamam")
                                .fontWeight(.bold)
                                .foregroundColor(Theme.darkBackground)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                                .background(Theme.goldGradient)
                                .cornerRadius(24)
                        }
                        .padding(.top, 8)
                    }
                    .padding(.vertical, 32)
                    .padding(.horizontal, 20)
                    .background(Theme.cardBackground)
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Theme.borderGold, lineWidth: 2)
                    )
                    .padding(.horizontal, 32)
                    .transition(.scale.combined(with: .opacity))
                }
                .zIndex(1)
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Uyarı"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Tamam"))
            )
        }
        .onAppear {
            fetchUsersList()
        }
    }
    
    private func fetchUsersList() {
        firestoreService.getAllUsers { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let users):
                    self.usersList = users
                case .failure(let error):
                    print("Error fetching users for targeting: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func sendNotification() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedTitle.isEmpty || trimmedMessage.isEmpty {
            alertMessage = "Lütfen başlık ve bildirim içeriğini doldurun."
            showAlert = true
            return
        }
        
        var targetUserIdsList: [String] = []
        if targetType == "single" {
            if singleSelectedUserId.isEmpty {
                alertMessage = "Lütfen hedef kullanıcıyı seçin."
                showAlert = true
                return
            }
            targetUserIdsList = [singleSelectedUserId]
        } else if targetType == "selected" {
            if selectedUserIds.isEmpty {
                alertMessage = "Lütfen en az bir kullanıcı seçin."
                showAlert = true
                return
            }
            targetUserIdsList = Array(selectedUserIds)
        }
        
        let senderId = Auth.auth().currentUser?.uid ?? "admin"
        
        isSending = true
        
        firestoreService.createNotificationRequest(
            title: trimmedTitle,
            body: trimmedMessage,
            targetType: targetType,
            targetUserIds: targetUserIdsList,
            targetGroup: targetGroup,
            senderId: senderId
        ) { error in
            DispatchQueue.main.async {
                isSending = false
                if let error = error {
                    alertMessage = "Talep oluşturulurken hata: \(error.localizedDescription)"
                    showAlert = true
                } else {
                    withAnimation(.spring()) {
                        showSuccess = true
                    }
                }
            }
        }
    }
}

#Preview {
    AdminNotificationView(onBack: {})
}
