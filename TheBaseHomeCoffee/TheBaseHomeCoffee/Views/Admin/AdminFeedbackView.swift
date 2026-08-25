import SwiftUI
import FirebaseFirestore

struct AdminFeedbackView: View {
    var onBack: () -> Void
    
    @State private var feedbacks: [Feedback] = []
    @State private var selectedStatusFilter = "PENDING"
    
    @State private var feedbackListener: ListenerRegistration?
    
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
                    
                    Text("Geri Bildirimler")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                // Status Filter
                HStack(spacing: 16) {
                    Button(action: { selectedStatusFilter = "PENDING" }) {
                        Text("Bekleyenler")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(selectedStatusFilter == "PENDING" ? Theme.primaryGold : Theme.cardBackground)
                            .foregroundColor(selectedStatusFilter == "PENDING" ? Theme.darkBackground : Theme.textPrimary)
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.borderGold, lineWidth: selectedStatusFilter == "PENDING" ? 0 : 1))
                    }
                    
                    Button(action: { selectedStatusFilter = "REVIEWED" }) {
                        Text("İncelenenler")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(selectedStatusFilter == "REVIEWED" ? Theme.primaryGold : Theme.cardBackground)
                            .foregroundColor(selectedStatusFilter == "REVIEWED" ? Theme.darkBackground : Theme.textPrimary)
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.borderGold, lineWidth: selectedStatusFilter == "REVIEWED" ? 0 : 1))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                
                let filteredFeedbacks = feedbacks.filter { $0.status == selectedStatusFilter }
                
                if filteredFeedbacks.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "envelope.badge.shield.halffilled")
                            .font(.system(size: 48))
                            .foregroundColor(Theme.textSecondary.opacity(0.3))
                        Text("Bu grupta geri bildirim bulunmamaktadır.")
                            .foregroundColor(Theme.textSecondary)
                            .font(.subheadline)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredFeedbacks) { feedback in
                                FeedbackAdminCard(feedback: feedback) {
                                    markAsReviewed(feedbackId: feedback.id)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
        }
        .onAppear {
            observeFeedbacks()
        }
        .onDisappear {
            feedbackListener?.remove()
        }
    }
    
    private func observeFeedbacks() {
        feedbackListener?.remove()
        feedbackListener = FirestoreService.shared.observeAllFeedbacks { fetchedFeedbacks in
            DispatchQueue.main.async {
                self.feedbacks = fetchedFeedbacks
            }
        }
    }
    
    private func markAsReviewed(feedbackId: String) {
        FirestoreService.shared.updateFeedbackStatus(feedbackId: feedbackId, newStatus: "REVIEWED") { error in
            if let error = error {
                print("Error reviewing feedback: \(error.localizedDescription)")
            }
        }
    }
}

struct FeedbackAdminCard: View {
    let feedback: Feedback
    var onReview: () -> Void
    
    @State private var isReplying = false
    @State private var replyText = ""
    @State private var isSubmitting = false
    @State private var errorMessage = ""
    
    var displayUserName: String {
        feedback.isAnonymous ? "Anonim Kullanıcı" : feedback.userName
    }
    
    var displayUserEmail: String {
        feedback.isAnonymous ? "E-posta Gizli" : feedback.userEmail
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(feedback.type)
                    .font(.caption2)
                    .fontWeight(.black)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(typeColor(feedback.type).opacity(0.15))
                    .foregroundColor(typeColor(feedback.type))
                    .cornerRadius(6)
                
                if feedback.isAnonymous {
                    HStack(spacing: 4) {
                        Image(systemName: "eye.slash.fill")
                            .font(.system(size: 10))
                        Text("Anonim")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(Theme.primaryGold)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Theme.primaryGold.opacity(0.1))
                    .cornerRadius(4)
                }
                
                Spacer()
                
                Text(formatDate(feedback.createdAt))
                    .font(.caption2)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Text(feedback.subject)
                .font(.headline)
                .bold()
                .foregroundColor(Theme.textPrimary)
            
            Text(feedback.message)
                .font(.subheadline)
                .foregroundColor(Theme.textPrimary.opacity(0.8))
                .lineSpacing(4)
            
            // Existing Admin Reply
            if let adminReply = feedback.adminReply {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "arrowshape.turn.up.left.fill")
                            .font(.caption2)
                            .foregroundColor(Theme.primaryGold)
                        Text("Yönetici Yanıtı:")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.primaryGold)
                        
                        Spacer()
                        
                        if let repliedAt = feedback.adminRepliedAt {
                            Text(formatDate(repliedAt))
                                .font(.system(size: 10))
                                .foregroundColor(Theme.textSecondary)
                        }
                    }
                    
                    Text(adminReply)
                        .font(.caption)
                        .foregroundColor(Theme.textPrimary)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
                .background(Theme.borderGold.opacity(0.4))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
            }
            
            Divider()
                .background(Theme.borderGold)
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        if feedback.isAnonymous {
                            Image(systemName: "person.badge.shield.exclamation.fill")
                                .font(.caption)
                                .foregroundColor(Theme.primaryGold)
                        }
                        Text(displayUserName)
                            .font(.caption)
                            .bold()
                            .foregroundColor(feedback.isAnonymous ? Theme.primaryGold : Theme.textPrimary)
                    }
                    Text(displayUserEmail)
                        .font(.caption2)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                if feedback.adminReply == nil && feedback.status == "PENDING" {
                    HStack(spacing: 8) {
                        Button(action: {
                            withAnimation {
                                isReplying.toggle()
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrowshape.turn.up.left.fill")
                                Text(isReplying ? "Kapat" : "Yanıtla")
                             }
                             .font(.caption)
                             .fontWeight(.bold)
                             .foregroundColor(Theme.primaryGold)
                             .padding(.horizontal, 10)
                             .padding(.vertical, 6)
                             .background(Theme.borderGold)
                             .cornerRadius(8)
                        }
                        
                        Button(action: onReview) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.shield.fill")
                                Text("İnceledim")
                            }
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.darkBackground)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.goldGradient)
                            .cornerRadius(8)
                        }
                    }
                }
            }
            
            // Collapsible Reply Form
            if isReplying {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                        .background(Theme.borderGold)
                    
                    Text("Yanıt Yazın")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    TextEditor(text: $replyText)
                        .frame(height: 80)
                        .padding(8)
                        .scrollContentBackground(.hidden)
                        .background(Theme.darkBackground)
                        .foregroundColor(Theme.textPrimary)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                        .font(.caption)
                    
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.caption2)
                            .foregroundColor(.red)
                    }
                    
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            withAnimation {
                                isReplying = false
                                errorMessage = ""
                            }
                        }) {
                            Text("İptal")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.textSecondary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                        }
                        
                        Button(action: submitReply) {
                            HStack {
                                if isSubmitting {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.darkBackground))
                                        .scaleEffect(0.8)
                                        .padding(.trailing, 4)
                                }
                                Text(isSubmitting ? "Gönderiliyor..." : "Yanıtı Gönder")
                                    .font(.caption)
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(Theme.darkBackground)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Theme.goldGradient)
                            .cornerRadius(8)
                        }
                        .disabled(isSubmitting)
                    }
                }
                .transition(.opacity)
            }
        }
        .padding()
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
        .padding(.horizontal, 20)
    }
    
    private func submitReply() {
        let trimmed = replyText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            errorMessage = "Lütfen boş bir yanıt göndermeyin."
            return
        }
        
        isSubmitting = true
        errorMessage = ""
        
        FirestoreService.shared.replyToFeedback(feedbackId: feedback.id, reply: trimmed) { error in
            DispatchQueue.main.async {
                isSubmitting = false
                if let error = error {
                    errorMessage = "Hata: \(error.localizedDescription)"
                } else {
                    withAnimation {
                        isReplying = false
                        replyText = ""
                    }
                }
            }
        }
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
    
    private func typeColor(_ type: String) -> Color {
        switch type {
        case "Şikayet":
            return .red
        case "Öneri":
            return .blue
        case "Teşekkür":
            return .green
        default:
            return Theme.primaryGold
        }
    }
}

#Preview {
    AdminFeedbackView(onBack: {})
}
