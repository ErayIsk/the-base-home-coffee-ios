import SwiftUI
import FirebaseFirestore

struct AdminRewardsListView: View {
    var onBack: () -> Void
    
    @State private var rewards: [UserReward] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var searchText = ""
    @State private var statusFilter = "all" // "all", "active", "used", "expired"
    @State private var listener: ListenerRegistration?
    
    var body: some View {
        ZStack {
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
                    
                    Text("Ödül & Hediye Raporları")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground.opacity(0.8))
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Theme.primaryGold)
                    
                    TextField("Müşteri adı veya hediye adı ara...", text: $searchText)
                        .foregroundColor(Theme.textPrimary)
                        .disableAutocorrection(true)
                }
                .padding()
                .background(Theme.cardBackground.opacity(0.6))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                
                // Filter Picker
                Picker("Durum Filtresi", selection: $statusFilter) {
                    Text("Tümü").tag("all")
                    Text("Aktif").tag("active")
                    Text("Kullanılmış").tag("used")
                    Text("Süresi Geçmiş").tag("expired")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
                
                if isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                        .scaleEffect(1.5)
                    Spacer()
                } else if !errorMessage.isEmpty {
                    Spacer()
                    Text("Veriler yüklenirken hata oluştu:\n\(errorMessage)")
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                    Spacer()
                } else {
                    let filteredRewards = getFilteredRewards()
                    
                    if filteredRewards.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "gift.fill")
                                .font(.largeTitle)
                                .foregroundColor(Theme.textSecondary.opacity(0.2))
                            Text("Aranan kriterlere uygun hediye bulunamadı.")
                                .foregroundColor(Theme.textSecondary)
                                .font(.subheadline)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredRewards) { reward in
                                    AdminRewardReportCard(reward: reward)
                                }
                            }
                            .padding(.vertical, 10)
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
    }
    
    private func observeRewards() {
        isLoading = true
        errorMessage = ""
        
        listener?.remove()
        listener = FirestoreService.shared.observeAllRewards { updatedRewards in
            DispatchQueue.main.async {
                self.isLoading = false
                self.rewards = updatedRewards
            }
        }
    }
    
    private func getFilteredRewards() -> [UserReward] {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        
        return rewards.filter { reward in
            // Search Text matching
            let matchesSearch = searchText.isEmpty ||
                reward.userName.localizedCaseInsensitiveContains(searchText) ||
                reward.rewardTitle.localizedCaseInsensitiveContains(searchText)
            
            // Status matching
            let matchesStatus: Bool
            switch statusFilter {
            case "active":
                matchesStatus = !reward.used && reward.status == "active" && reward.expiresAt > now
            case "used":
                matchesStatus = reward.used || reward.status == "used"
            case "expired":
                matchesStatus = !reward.used && (reward.status == "expired" || reward.expiresAt <= now)
            default:
                matchesStatus = true // "all"
            }
            
            return matchesSearch && matchesStatus
        }
    }
}

struct AdminRewardReportCard: View {
    let reward: UserReward
    
    var isExpired: Bool {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return reward.expiresAt < now
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(reward.userName)
                    .font(.headline)
                    .bold()
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Text(formatSource(reward.sourceType))
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primaryGold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.darkBackground)
                    .cornerRadius(6)
            }
            
            Text(reward.rewardTitle)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(Theme.textPrimary.opacity(0.9))
            
            HStack {
                Text("Kazanım: \(formatDate(reward.createdAt))")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text("Son Kullanım: \(formatDate(reward.expiresAt))")
                    .font(.system(size: 10))
                    .foregroundColor(isExpired ? .red : Theme.textSecondary)
            }
            .padding(.top, 2)
            
            Divider()
                .background(Theme.borderGold.opacity(0.3))
                .padding(.vertical, 2)
            
            HStack {
                if reward.used {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Kullanıldı")
                    }
                    .font(.caption)
                    .bold()
                    .foregroundColor(.red)
                    
                    if let usedAt = reward.usedAt {
                        Spacer()
                        Text("Kullanım: \(formatDate(usedAt))")
                            .font(.system(size: 9))
                            .foregroundColor(Theme.textSecondary)
                    }
                } else if isExpired {
                    HStack(spacing: 4) {
                        Image(systemName: "hourglass.badge.xmark")
                        Text("Süresi Doldu")
                    }
                    .font(.caption)
                    .bold()
                    .foregroundColor(.gray)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "gift")
                        Text("Aktif / Bekliyor")
                    }
                    .font(.caption)
                    .bold()
                    .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(reward.used ? Color.red.opacity(0.3) : (isExpired ? Color.gray.opacity(0.3) : Theme.borderGold), lineWidth: 1))
        .padding(.horizontal, 20)
    }
    
    private func formatSource(_ type: String) -> String {
        switch type {
        case "wheel": return "ÇARK"
        case "mysteryBox": return "KUTU"
        case "adminGift": return "YÖNETİCİ"
        case "campaign": return "KAMPANYA"
        default: return type.uppercased()
        }
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
}
