import SwiftUI
import FirebaseFirestore

struct AdminCampaignsView: View {
    var onBack: () -> Void
    
    @State private var badge: String = ""
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var campaigns: [Campaign] = []
    
    @State private var isSubmitting: Bool = false
    @State private var selectedCampaignId: String? = nil
    
    @State private var alertMessage: String = ""
    @State private var showAlert: Bool = false
    @State private var listener: ListenerRegistration? = nil
    
    private let firestoreService = FirestoreService.shared
    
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
                    
                    Text("📢 Kampanya Yönetimi")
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
                        // Title / Form Header
                        VStack(alignment: .leading, spacing: 6) {
                            Text(selectedCampaignId == nil ? "Yeni Kampanya Ekle" : "Kampanyayı Düzenle")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(Theme.textPrimary)
                            
                            Text("badge (örn: 'Sıcak Fırsat'), başlık ve kampanya açıklamalarını girerek kampanyayı kaydedin.")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        // Input Fields Card
                        VStack(spacing: 16) {
                            // Badge Input
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Kampanya Rozeti (Badge)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.primaryGold)
                                
                                TextField("Örn: YENİ, %20 İNDİRİM", text: $badge)
                                    .padding()
                                    .background(Theme.darkBackground)
                                    .foregroundColor(Theme.textPrimary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Theme.borderGold, lineWidth: 1.5)
                                    )
                            }
                            
                            // Title Input
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Kampanya Başlığı")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.primaryGold)
                                
                                TextField("Örn: Haftanın Kahvesi Kampanyası", text: $title)
                                    .padding()
                                    .background(Theme.darkBackground)
                                    .foregroundColor(Theme.textPrimary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Theme.borderGold, lineWidth: 1.5)
                                    )
                            }
                            
                            // Description Input
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Kampanya Açıklaması")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.primaryGold)
                                
                                TextEditor(text: $description)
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
                            
                            // Form Submit / Cancel Buttons
                            HStack(spacing: 12) {
                                if selectedCampaignId != nil {
                                    Button(action: cancelEdit) {
                                        Text("İptal")
                                            .fontWeight(.bold)
                                            .foregroundColor(Theme.textPrimary)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 48)
                                            .background(Theme.cardBackground)
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Theme.borderGold, lineWidth: 1.5)
                                            )
                                    }
                                }
                                
                                Button(action: saveCampaign) {
                                    HStack {
                                        if isSubmitting {
                                            ProgressView()
                                                .tint(Theme.darkBackground)
                                                .padding(.trailing, 8)
                                        }
                                        Text(selectedCampaignId == nil ? "Kampanya Ekle" : "Değişiklikleri Kaydet")
                                            .fontWeight(.bold)
                                    }
                                    .foregroundColor(Theme.darkBackground)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Theme.goldGradient)
                                    .cornerRadius(12)
                                }
                                .disabled(isSubmitting)
                            }
                            .padding(.top, 8)
                        }
                        .padding()
                        .frostedGlassCard()
                        .padding(.horizontal, 20)
                        
                        // Campaigns List Title
                        Text("Mevcut Genel Kampanyalar")
                            .font(.title3)
                            .fontWeight(.black)
                            .foregroundColor(Theme.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        
                        // Campaigns list
                        if campaigns.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "megaphone")
                                    .font(.system(size: 40))
                                    .foregroundColor(Theme.textSecondary)
                                Text("Henüz aktif bir genel kampanya bulunmuyor.")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            VStack(spacing: 16) {
                                ForEach(campaigns) { campaign in
                                    HStack(alignment: .top, spacing: 16) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(campaign.badge)
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(Theme.darkBackground)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Theme.primaryGold)
                                                .cornerRadius(6)
                                            
                                            Text(campaign.title)
                                                .font(.headline)
                                                .fontWeight(.bold)
                                                .foregroundColor(Theme.textPrimary)
                                            
                                            Text(campaign.description)
                                                .font(.caption)
                                                .foregroundColor(Theme.textSecondary)
                                                .lineLimit(3)
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(spacing: 12) {
                                            Button(action: { editCampaign(campaign) }) {
                                                Image(systemName: "pencil")
                                                    .foregroundColor(Theme.primaryGold)
                                                    .padding(8)
                                                    .background(Theme.cardBackground)
                                                    .clipShape(Circle())
                                            }
                                            
                                            Button(action: { deleteCampaign(campaign.id) }) {
                                                Image(systemName: "trash")
                                                    .foregroundColor(Theme.accentRose)
                                                    .padding(8)
                                                    .background(Theme.cardBackground)
                                                    .clipShape(Circle())
                                            }
                                        }
                                    }
                                    .padding()
                                    .frostedGlassCard()
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .onAppear(perform: startListening)
        .onDisappear(perform: stopListening)
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Bilgi"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Tamam"))
            )
        }
    }
    
    private func startListening() {
        stopListening()
        listener = firestoreService.observeCampaigns { updatedCampaigns in
            DispatchQueue.main.async {
                self.campaigns = updatedCampaigns
            }
        }
    }
    
    private func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    private func saveCampaign() {
        let trimmedBadge = badge.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedBadge.isEmpty || trimmedTitle.isEmpty || trimmedDesc.isEmpty {
            alertMessage = "Lütfen tüm alanları doldurun."
            showAlert = true
            return
        }
        
        isSubmitting = true
        
        if let editId = selectedCampaignId {
            firestoreService.updateCampaign(campaignId: editId, badge: trimmedBadge, title: trimmedTitle, description: trimmedDesc) { error in
                DispatchQueue.main.async {
                    isSubmitting = false
                    if let error = error {
                        alertMessage = "Kampanya güncellenirken hata: \(error.localizedDescription)"
                        showAlert = true
                    } else {
                        cancelEdit()
                    }
                }
            }
        } else {
            let id = UUID().uuidString
            let currentTime = NetworkTimeService.shared.getTrustedTimeMs()
            let newCampaign = Campaign(id: id, badge: trimmedBadge, title: trimmedTitle, description: trimmedDesc, createdAt: currentTime)
            
            firestoreService.addCampaign(campaign: newCampaign) { error in
                DispatchQueue.main.async {
                    isSubmitting = false
                    if let error = error {
                        alertMessage = "Kampanya eklenirken hata: \(error.localizedDescription)"
                        showAlert = true
                    } else {
                        badge = ""
                        title = ""
                        description = ""
                    }
                }
            }
        }
    }
    
    private func editCampaign(_ campaign: Campaign) {
        selectedCampaignId = campaign.id
        badge = campaign.badge
        title = campaign.title
        description = campaign.description
    }
    
    private func cancelEdit() {
        selectedCampaignId = nil
        badge = ""
        title = ""
        description = ""
    }
    
    private func deleteCampaign(_ id: String) {
        firestoreService.deleteCampaign(campaignId: id) { error in
            DispatchQueue.main.async {
                if let error = error {
                    alertMessage = "Kampanya silinirken hata: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}

#Preview {
    AdminCampaignsView(onBack: {})
}
