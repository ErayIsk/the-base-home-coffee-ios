import SwiftUI
import FirebaseAuth

struct AdminUserManagementView: View {
    var onBack: () -> Void
    
    @State private var users: [User] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var successMessage = ""
    
    @State private var userToDelete: User? = nil
    @State private var showDeleteConfirmation = false
    @State private var selectedUserForDetails: User? = nil
    @State private var searchText = ""
    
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
                    
                    Text("Kullanıcı Yönetimi")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Theme.textSecondary)
                    
                    TextField("Kullanıcı adı veya e-posta ara...", text: $searchText)
                        .foregroundColor(Theme.textPrimary)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Theme.textSecondary)
                        }
                    }
                }
                .padding(12)
                .background(Theme.cardBackground.opacity(0.6))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                
                if isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                        .scaleEffect(1.5)
                    Spacer()
                } else if !errorMessage.isEmpty {
                    Spacer()
                    Text("Bir hata oluştu:\n\(errorMessage)")
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if !successMessage.isEmpty {
                                HStack {
                                    Text(successMessage)
                                        .font(.caption)
                                        .foregroundColor(Theme.darkBackground)
                                        .fontWeight(.bold)
                                    Spacer()
                                    Button(action: { successMessage = "" }) {
                                        Image(systemName: "xmark")
                                            .font(.caption2)
                                            .foregroundColor(Theme.darkBackground)
                                    }
                                }
                                .padding()
                                .background(Theme.goldGradient)
                                .cornerRadius(10)
                                .padding(.horizontal, 20)
                            }
                            
                            ForEach(filteredSortedUsers) { user in
                                UserManagementCard(
                                    user: user,
                                    onUpdateRole: { newRole in
                                        updateUserRole(uid: user.uid, newRole: newRole)
                                    },
                                    onUpdatePoints: { newPoints in
                                        updateUserPoints(uid: user.uid, newPoints: newPoints)
                                    },
                                    onAddGift: { giftTitle in
                                        addUserGift(uid: user.uid, name: user.fullName, giftTitle: giftTitle)
                                    },
                                    onRemoveGift: { index in
                                        removeUserGift(uid: user.uid, gifts: user.gifts, index: index)
                                    },
                                    onTapDetails: {
                                        selectedUserForDetails = user
                                    },
                                    onDeleteUser: {
                                        userToDelete = user
                                        showDeleteConfirmation = true
                                    },
                                    onResetWheel: {
                                        resetUserWheel(uid: user.uid)
                                    }
                                )
                            }
                        }
                        .padding(.vertical, 16)
                    }
                }
            }
        }
        .onAppear {
            fetchUsers()
        }
        .sheet(item: $selectedUserForDetails) { user in
            UserDetailSheet(user: user, onResetWheel: {
                resetUserWheel(uid: user.uid)
                selectedUserForDetails = nil
            }, onDeleteUser: {
                userToDelete = user
                showDeleteConfirmation = true
                selectedUserForDetails = nil
            })
        }
        .alert("Kullanıcıyı Sil", isPresented: $showDeleteConfirmation, presenting: userToDelete) { user in
            Button("Sil", role: .destructive) {
                deleteUser(uid: user.uid)
            }
            Button("İptal", role: .cancel) {}
        } message: { user in
            Text("\(user.fullName) isimli kullanıcıyı silmek istediğinize emin misiniz? Bu işlem geri alınamaz ve kullanıcıya ait tüm ödüller, şikayetler, siparişler ve loglar silinecektir.")
        }
    }
    
    private var filteredSortedUsers: [User] {
        var result = users
        
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter { user in
                user.fullName.lowercased().contains(query) ||
                user.email.lowercased().contains(query)
            }
        }
        
        result.sort { u1, u2 in
            u1.fullName.localizedCaseInsensitiveCompare(u2.fullName) == .orderedAscending
        }
        
        return result
    }
    
    private func fetchUsers() {
        isLoading = true
        errorMessage = ""
        
        FirestoreService.shared.getAllUsers { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let fetchedUsers):
                    self.users = fetchedUsers
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func updateUserRole(uid: String, newRole: String) {
        successMessage = ""
        FirestoreService.shared.updateUserRole(uid: uid, newRole: newRole) { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Rol güncellenirken hata oluştu: \(error.localizedDescription)"
                } else {
                    self.successMessage = "Rol başarıyla \(newRole.uppercased()) olarak güncellendi."
                    fetchUsers()
                }
            }
        }
    }
    
    private func updateUserPoints(uid: String, newPoints: Int) {
        successMessage = ""
        FirestoreService.shared.updateUserPoints(uid: uid, newPoints: newPoints) { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Puan güncellenirken hata oluştu: \(error.localizedDescription)"
                } else {
                    let cappedPoints = min(200, newPoints)
                    self.successMessage = "Kullanıcı puanı başarıyla \(cappedPoints) olarak güncellendi."
                    fetchUsers()
                }
            }
        }
    }
    
    private func addUserGift(uid: String, name: String, giftTitle: String) {
        successMessage = ""
        FirestoreService.shared.addAdminGiftToUser(userId: uid, userName: name, giftTitle: giftTitle) { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Hediye eklenirken hata oluştu: \(error.localizedDescription)"
                } else {
                    self.successMessage = "Hediye başarıyla eklendi ve QR kodu oluşturuldu."
                    fetchUsers()
                }
            }
        }
    }
    
    private func removeUserGift(uid: String, gifts: [String], index: Int) {
        successMessage = ""
        var updatedGifts = gifts
        if index >= 0 && index < updatedGifts.count {
            updatedGifts.remove(at: index)
            FirestoreService.shared.updateUserGifts(uid: uid, newGifts: updatedGifts) { error in
                DispatchQueue.main.async {
                    if let error = error {
                        self.errorMessage = "Hediye silinirken hata oluştu: \(error.localizedDescription)"
                    } else {
                        self.successMessage = "Hediye başarıyla silindi."
                        fetchUsers()
                    }
                }
            }
        }
    }
    
    private func deleteUser(uid: String) {
        guard let currentAdmin = Auth.auth().currentUser else {
            self.errorMessage = "Yönetici oturumu bulunamadı."
            return
        }
        successMessage = ""
        isLoading = true
        
        FirestoreService.shared.deleteUserFully(userId: uid, adminId: currentAdmin.uid, adminEmail: currentAdmin.email ?? "") { error in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    self.errorMessage = "Kullanıcı silinirken hata oluştu: \(error.localizedDescription)"
                } else {
                    self.successMessage = "Kullanıcı ve ilişkili tüm verileri başarıyla silindi."
                    fetchUsers()
                }
            }
        }
    }
    
    private func resetUserWheel(uid: String) {
        successMessage = ""
        FirestoreService.shared.resetUserWheelSpin(uid: uid) { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Çark çevrimi sıfırlanırken hata oluştu: \(error.localizedDescription)"
                } else {
                    self.successMessage = "Kullanıcı çark çevirme hakkı başarıyla sıfırlandı."
                    fetchUsers()
                }
            }
        }
    }
}

struct UserManagementCard: View {
    let user: User
    var onUpdateRole: (String) -> Void
    var onUpdatePoints: (Int) -> Void
    var onAddGift: (String) -> Void
    var onRemoveGift: (Int) -> Void
    var onTapDetails: () -> Void
    var onDeleteUser: () -> Void
    var onResetWheel: () -> Void
    
    @State private var isEditingPoints = false
    @State private var pointsInputString = ""
    @State private var isAddingCustomGift = false
    @State private var customGiftString = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(user.fullName)
                            .font(.headline)
                            .bold()
                            .foregroundColor(Theme.textPrimary)
                        
                        Button(action: onTapDetails) {
                            Image(systemName: "info.circle")
                                .foregroundColor(Theme.primaryGold)
                                .font(.subheadline)
                        }
                    }
                    
                    Text(user.email)
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                if isEditingPoints {
                    HStack(spacing: 8) {
                        TextField("Puan", text: $pointsInputString)
                            .keyboardType(.numberPad)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .frame(width: 70)
                            .background(Theme.darkBackground)
                            .foregroundColor(Theme.textPrimary)
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                        
                        Button(action: {
                            if let newPoints = Int(pointsInputString) {
                                onUpdatePoints(newPoints)
                                isEditingPoints = false
                            }
                        }) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.green)
                        }
                        
                        Button(action: {
                            isEditingPoints = false
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.red)
                        }
                    }
                } else {
                    HStack(spacing: 8) {
                        Text("\(user.points) Puan")
                            .font(.subheadline)
                            .fontWeight(.black)
                            .foregroundColor(Theme.secondaryGold)
                        
                        Button(action: {
                            pointsInputString = String(user.points)
                            isEditingPoints = true
                        }) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Theme.primaryGold)
                        }
                    }
                }
            }
            
            Divider()
                .background(Theme.borderGold)
            
            // Kazanılan Ödüller Section
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("🎁 Kazanılan Kampanya Ödülleri:")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.primaryGold)
                    
                    Spacer()
                    
                    Menu {
                        Button("+50 Puan") { addGift("+50 Puan") }
                        Button("+10 Puan") { addGift("+10 Puan") }
                        Button("Bedava Filtre Kahve") { addGift("Bedava Filtre Kahve") }
                        Button("Bedava Latte") { addGift("Bedava Latte") }
                        Button("Bedava Americano") { addGift("Bedava Americano") }
                        
                        #if os(iOS)
                        Divider()
                        #endif
                        
                        Button("Özel Ödül Ekle...") {
                            customGiftString = ""
                            withAnimation {
                                isAddingCustomGift = true
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                                .font(.caption)
                            Text("Ekle")
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(Theme.secondaryGold)
                    }
                }
                
                if isAddingCustomGift {
                    HStack(spacing: 8) {
                        TextField("Özel Ödül Adı", text: $customGiftString)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.darkBackground)
                            .foregroundColor(Theme.textPrimary)
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                            .font(.caption)
                        
                        Button(action: {
                            let trimmed = customGiftString.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !trimmed.isEmpty {
                                addGift(trimmed)
                                withAnimation {
                                    isAddingCustomGift = false
                                }
                            }
                        }) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.green)
                        }
                        
                        Button(action: {
                            withAnimation {
                                isAddingCustomGift = false
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.red)
                        }
                    }
                    .transition(.opacity)
                }
                
                if user.gifts.isEmpty {
                    Text("Henüz kazanılmış bir ödül bulunmuyor.")
                        .font(.caption2)
                        .foregroundColor(Theme.textSecondary)
                        .italic()
                } else {
                    VStack(spacing: 6) {
                        ForEach(user.gifts.indices, id: \.self) { index in
                            HStack {
                                Text("•  \(user.gifts[index])")
                                    .font(.caption)
                                    .foregroundColor(Theme.textPrimary)
                                
                                Spacer()
                                
                                Button(action: {
                                    removeGift(at: index)
                                }) {
                                    Image(systemName: "trash")
                                        .font(.caption2)
                                        .foregroundColor(Theme.accentRose)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.borderGold.opacity(0.4))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            
            Divider()
                .background(Theme.borderGold)
            
            HStack {
                Text("Kullanıcı Rolü:")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                
                Spacer()
                
                Menu {
                    Button("User (Müşteri)") { onUpdateRole("user") }
                    Button("Admin (Yönetici)") { onUpdateRole("admin") }
                    Button("Owner (Sahip)") { onUpdateRole("owner") }
                } label: {
                    HStack(spacing: 6) {
                        Text(user.role.uppercased())
                            .font(.caption)
                            .fontWeight(.bold)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2)
                    }
                    .foregroundColor(roleColor(user.role))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(roleColor(user.role).opacity(0.15))
                    .cornerRadius(8)
                }
            }
            
            Divider()
                .background(Theme.borderGold)
            
            HStack(spacing: 12) {
                if user.hasSpunWheel {
                    Button(action: onResetWheel) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Çarkı Sıfırla")
                        }
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.85))
                        .cornerRadius(6)
                    }
                }
                
                Spacer()
                
                Button(action: onDeleteUser) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                        Text("Kullanıcıyı Sil")
                    }
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Color.red.opacity(0.85))
                    .cornerRadius(6)
                }
            }
            .padding(.top, 4)
        }
        .padding()
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
        .padding(.horizontal, 20)
    }
    
    private func addGift(_ gift: String) {
        onAddGift(gift)
    }
    
    private func removeGift(at index: Int) {
        onRemoveGift(index)
    }
    
    private func roleColor(_ role: String) -> Color {
        switch role {
        case "owner":
            return .red
        case "admin":
            return .orange
        default:
            return .blue
        }
    }
}

struct UserDetailSheet: View {
    let user: User
    var onResetWheel: () -> Void
    var onDeleteUser: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Theme.darkBackground
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Pull Bar
                Capsule()
                    .fill(Theme.textSecondary.opacity(0.3))
                    .frame(width: 40, height: 6)
                    .padding(.top, 12)
                
                Text("Kullanıcı Detayları")
                    .font(.system(.title3, design: .serif))
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                
                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(label: "Ad Soyad", value: user.fullName)
                    DetailRow(label: "E-posta", value: user.email)
                    DetailRow(label: "Puan", value: "\(user.points) Puan")
                    DetailRow(label: "Rol", value: user.role.uppercased())
                    DetailRow(label: "Şans Çarkı", value: user.hasSpunWheel ? "Çevrildi (\(user.wheelReward))" : "Çevrilmedi")
                    
                    Text("Kazanılan Hediyeler:")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.primaryGold)
                        .padding(.top, 8)
                    
                    if user.gifts.isEmpty {
                        Text("Aktif hediye bulunmuyor.")
                            .font(.caption)
                            .foregroundColor(Theme.textSecondary)
                            .italic()
                    } else {
                        ForEach(user.gifts, id: \.self) { gift in
                            Text("• \(gift)")
                                .font(.caption)
                                .foregroundColor(Theme.textPrimary)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardBackground.opacity(0.6))
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
                .padding(.horizontal, 24)
                
                Spacer()
                
                VStack(spacing: 12) {
                    if user.hasSpunWheel {
                        Button(action: onResetWheel) {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                Text("ÇARK ÇEVİRME HAKKINI SIFIRLA")
                            }
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                    
                    Button(action: onDeleteUser) {
                        HStack {
                            Image(systemName: "trash")
                            Text("KULLANICIYI TAMAMEN SİL")
                        }
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    
                    Button(action: { dismiss() }) {
                        Text("KAPAT")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.primaryGold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Theme.cardBackground.opacity(0.5))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text("\(label):")
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textPrimary)
        }
    }
}

#Preview {
    AdminUserManagementView(onBack: {})
}
