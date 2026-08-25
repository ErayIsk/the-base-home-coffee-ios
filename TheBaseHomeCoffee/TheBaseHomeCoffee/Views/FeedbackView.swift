import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct FeedbackView: View {
    let userData: UserHomeData
    var onBack: () -> Void
    
    @State private var selectedSegment = 0 // 0: Yeni Mesaj, 1: Taleplerim
    @State private var feedbacks: [Feedback] = []
    @State private var listener: ListenerRegistration?
    @State private var selectedFeedbackForDetail: Feedback? = nil
    
    @State private var selectedType = "Öneri"
    @State private var subject = ""
    @State private var message = ""
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var errorMessage = ""
    @State private var isAnonymous = false
    
    let feedbackTypes = ["Öneri", "Şikayet", "Teşekkür"]
    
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
                    
                    Text("Görüş Bildir")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                // Segmented Picker
                Picker("Görüş Sekmesi", selection: $selectedSegment) {
                    Text("Yeni Mesaj").tag(0)
                    Text("Taleplerim").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                
                if selectedSegment == 0 {
                    // New Feedback Form
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            // Info Text
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Fikirleriniz Bizim İçin Değerli")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.textPrimary)
                                
                                Text("The Base Home Coffee deneyiminizi geliştirmek için her türlü öneri, şikayet veya teşekkür mesajlarınızı yazabilirsiniz.")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                                    .lineSpacing(4)
                            }
                            
                            // Type Selection
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Geri Bildirim Türü")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                HStack(spacing: 12) {
                                    ForEach(feedbackTypes, id: \.self) { type in
                                        Button(action: {
                                            selectedType = type
                                        }) {
                                            Text(type)
                                                .font(.subheadline)
                                                .fontWeight(.bold)
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 12)
                                                .background(selectedType == type ? Theme.primaryGold : Theme.cardBackground)
                                                .foregroundColor(selectedType == type ? Theme.darkBackground : Theme.textPrimary)
                                                .cornerRadius(12)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(Theme.borderGold, lineWidth: selectedType == type ? 0 : 1)
                                                )
                                        }
                                    }
                                }
                            }
                            
                            // Subject
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Konu Başlığı")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                TextField("Konuyu kısaca özetleyin...", text: $subject)
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // Message Description
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Detaylı Mesajınız")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                TextEditor(text: $message)
                                    .frame(height: 160)
                                    .padding(12)
                                    .scrollContentBackground(.hidden)
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // Anonymity Option (Kimlik Gizleme)
                            Button(action: {
                                withAnimation {
                                    isAnonymous.toggle()
                                }
                            }) {
                                HStack(spacing: 12) {
                                    Image(systemName: isAnonymous ? "checkmark.square.fill" : "square")
                                        .font(.system(size: 20))
                                        .foregroundColor(isAnonymous ? Theme.primaryGold : Theme.textSecondary)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Kimliğimi Gizle")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(Theme.textPrimary)
                                        Text("Geri bildirimi anonim olarak gönder, isminiz ve e-postanız yöneticilerden gizlensin.")
                                            .font(.caption2)
                                            .foregroundColor(Theme.textSecondary)
                                            .multilineTextAlignment(.leading)
                                    }
                                    Spacer()
                                }
                                .padding()
                                .background(Theme.cardBackground.opacity(0.3))
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(isAnonymous ? Theme.primaryGold.opacity(0.5) : Theme.borderGold, lineWidth: 1))
                            }
                            
                            if !errorMessage.isEmpty {
                                Text(errorMessage)
                                    .foregroundColor(.red)
                                    .font(.subheadline)
                                    .padding(.horizontal, 4)
                            }
                            
                            // Submit Button
                            Button(action: submitFeedback) {
                                HStack {
                                    if isSubmitting {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.darkBackground))
                                            .padding(.trailing, 8)
                                    }
                                    Text(isSubmitting ? "Gönderiliyor..." : "Geri Bildirimi Gönder")
                                        .fontWeight(.bold)
                                }
                                .font(.headline)
                                .foregroundColor(Theme.darkBackground)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Theme.goldGradient)
                                .cornerRadius(16)
                                .shadow(color: Theme.primaryGold.opacity(0.3), radius: 6, x: 0, y: 3)
                            }
                            .disabled(isSubmitting)
                        }
                        .padding(20)
                    }
                } else {
                    // Feedback History list
                    if feedbacks.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "envelope.fill")
                                .font(.system(size: 64))
                                .foregroundColor(Theme.textSecondary.opacity(0.3))
                            
                            Text("Gönderilmiş Görüşünüz Bulunmuyor")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            Text("Bize iletmek istediğiniz öneri veya şikayetleri Yeni Mesaj sekmesinden gönderebilirsiniz.")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(feedbacks) { feedback in
                                    Button(action: {
                                        selectedFeedbackForDetail = feedback
                                    }) {
                                        HStack(spacing: 16) {
                                            Text(feedbackEmoji(feedback.type))
                                                .font(.system(size: 28))
                                                .padding(8)
                                                .background(Theme.darkBackground)
                                                .clipShape(Circle())
                                                .overlay(Circle().stroke(Theme.borderGold, lineWidth: 1))
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Text(feedback.subject)
                                                        .font(.headline)
                                                        .bold()
                                                        .foregroundColor(Theme.textPrimary)
                                                        .lineLimit(1)
                                                    
                                                    Spacer()
                                                    
                                                    if feedback.adminReply != nil && feedback.replySeenByUser == false {
                                                        Circle()
                                                            .fill(Theme.primaryGold)
                                                            .frame(width: 8, height: 8)
                                                    }
                                                }
                                                
                                                Text(feedback.message)
                                                    .font(.caption)
                                                    .foregroundColor(Theme.textSecondary)
                                                    .lineLimit(1)
                                                
                                                HStack {
                                                    Text(formatDate(feedback.createdAt))
                                                        .font(.system(size: 10))
                                                        .foregroundColor(.gray)
                                                    
                                                    Spacer()
                                                    
                                                    Text(feedback.status == "REVIEWED" ? "Yanıtlandı" : "Bekliyor")
                                                        .font(.system(size: 10, weight: .bold))
                                                        .foregroundColor(feedback.status == "REVIEWED" ? .green : Theme.secondaryGold)
                                                }
                                                .padding(.top, 2)
                                            }
                                        }
                                        .padding()
                                        .background(Theme.cardBackground.opacity(0.6))
                                        .cornerRadius(16)
                                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
                                        .padding(.horizontal, 20)
                                    }
                                }
                            }
                            .padding(.vertical, 16)
                        }
                    }
                }
            }
            
            // Success Alert Modal
            if showSuccess {
                ZStack {
                    Color.black.opacity(0.8)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Text("🎉")
                            .font(.system(size: 64))
                        
                        Text("Teşekkürler!")
                            .font(.title2)
                            .bold()
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Geri bildiriminiz başarıyla iletildi. Görüşlerinizi titizlikle inceleyeceğiz.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        
                        Button(action: {
                            showSuccess = false
                            selectedSegment = 1 // Switch to history list
                        }) {
                            Text("Kapat")
                                .fontWeight(.bold)
                                .foregroundColor(Theme.darkBackground)
                                .padding(.vertical, 12)
                                .frame(width: 160)
                                .background(Theme.goldGradient)
                                .cornerRadius(10)
                        }
                    }
                    .padding(32)
                    .background(Theme.cardBackground)
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.borderGold, lineWidth: 1.5))
                    .padding(24)
                }
            }
        }
        .onAppear {
            observeFeedbacks()
        }
        .onDisappear {
            listener?.remove()
        }
        .sheet(item: $selectedFeedbackForDetail) { feedback in
            UserFeedbackDetailSheet(feedback: feedback) {
                // When viewed, mark as seen in Firestore
                if feedback.adminReply != nil && feedback.replySeenByUser == false {
                    FirestoreService.shared.markFeedbackReplyAsSeen(feedbackId: feedback.id)
                }
            }
        }
    }
    
    private func observeFeedbacks() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        listener?.remove()
        listener = FirestoreService.shared.observeUserFeedbacks(userId: uid) { fetchedFeedbacks in
            DispatchQueue.main.async {
                self.feedbacks = fetchedFeedbacks
            }
        }
    }
    
    private func submitFeedback() {
        let trimmedSubject = subject.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedSubject.isEmpty || trimmedMessage.isEmpty {
            errorMessage = "Lütfen konu başlığını ve mesaj alanını doldurun."
            return
        }
        
        guard let currentUid = Auth.auth().currentUser?.uid else {
            errorMessage = "Kullanıcı oturumu bulunamadı."
            return
        }
        
        isSubmitting = true
        errorMessage = ""
        
        let feedback = Feedback(
            userId: currentUid,
            userName: userData.fullName,
            userEmail: Auth.auth().currentUser?.email ?? "",
            type: selectedType,
            subject: trimmedSubject,
            message: trimmedMessage,
            isAnonymous: isAnonymous
        )
        
        FirestoreService.shared.submitFeedback(feedback: feedback) { error in
            DispatchQueue.main.async {
                isSubmitting = false
                if let error = error {
                    errorMessage = "Geri bildirim gönderilirken hata oluştu: \(error.localizedDescription)"
                } else {
                    subject = ""
                    message = ""
                    withAnimation {
                        showSuccess = true
                    }
                }
            }
        }
    }
    
    private func feedbackEmoji(_ type: String) -> String {
        switch type {
        case "Şikayet": return "⚠️"
        case "Öneri": return "💡"
        case "Teşekkür": return "🙏"
        default: return "✉️"
        }
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
}

struct UserFeedbackDetailSheet: View {
    let feedback: Feedback
    var onViewed: () -> Void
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
                
                Text("Mesaj Detayı")
                    .font(.system(.title3, design: .serif))
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(feedback.type)
                                .font(.caption2)
                                .fontWeight(.black)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Theme.borderGold.opacity(0.2))
                                .foregroundColor(Theme.primaryGold)
                                .cornerRadius(6)
                            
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
                            .foregroundColor(Theme.textPrimary.opacity(0.85))
                            .lineSpacing(4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        if let reply = feedback.adminReply {
                            Divider()
                                .background(Theme.borderGold)
                            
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
                                
                                Text(reply)
                                    .font(.caption)
                                    .foregroundColor(Theme.textPrimary)
                                    .lineSpacing(3)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding()
                            .background(Theme.borderGold.opacity(0.3))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                        }
                    }
                    .padding()
                    .background(Theme.cardBackground.opacity(0.6))
                    .cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
                    .padding(.horizontal, 24)
                }
                
                Button(action: {
                    onViewed()
                    dismiss()
                }) {
                    Text("KAPAT")
                        .font(.headline)
                        .bold()
                        .foregroundColor(Theme.darkBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.goldGradient)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
}
