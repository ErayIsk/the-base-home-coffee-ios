import SwiftUI
import FirebaseAuth

struct CheckoutView: View {
    @ObservedObject var cartManager = CartManager.shared
    let userData: UserHomeData
    
    var onBack: () -> Void
    var onOrderPlaced: () -> Void
    
    @State private var paymentMethod = "Kredi Kartı"
    @State private var notes = ""
    @State private var isPlacingOrder = false
    @State private var orderSuccess = false
    @State private var errorMessage = ""
    
    let paymentMethods = ["Kredi Kartı", "Nakit", "Kahve Puanı"]
    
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
                    
                    Text("Ödeme")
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
                    VStack(alignment: .leading, spacing: 24) {
                        // Order Summary
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sipariş Özeti")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            VStack(spacing: 12) {
                                ForEach(cartManager.cartItems) { item in
                                    HStack {
                                        Text("\(item.quantity)x \(item.product.name)")
                                            .font(.subheadline)
                                            .foregroundColor(Theme.textPrimary)
                                        Spacer()
                                        Text("₺\(Int(item.subtotal))")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                }
                                
                                Divider()
                                    .background(Theme.borderGold)
                                
                                HStack {
                                    Text("Toplam Tutar")
                                        .font(.headline)
                                        .foregroundColor(Theme.textPrimary)
                                    Spacer()
                                    Text("₺\(Int(cartManager.getTotalAmount()))")
                                        .font(.headline)
                                        .fontWeight(.black)
                                        .foregroundColor(Theme.primaryGold)
                                }
                            }
                            .padding()
                            .background(Theme.cardBackground.opacity(0.6))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        
                        // Payment Method
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Ödeme Yöntemi")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            HStack(spacing: 12) {
                                ForEach(paymentMethods, id: \.self) { method in
                                    Button(action: {
                                        paymentMethod = method
                                    }) {
                                        Text(method)
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(paymentMethod == method ? Theme.primaryGold : Theme.cardBackground)
                                            .foregroundColor(paymentMethod == method ? Theme.darkBackground : Theme.textPrimary)
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Theme.borderGold, lineWidth: paymentMethod == method ? 0 : 1)
                                            )
                                    }
                                }
                            }
                        }
                        
                        // Order Notes
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sipariş Notu")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            TextField("Örn: Şeker istemiyorum, az buzlu olsun...", text: $notes)
                                .padding()
                                .background(Theme.cardBackground.opacity(0.6))
                                .cornerRadius(12)
                                .foregroundColor(Theme.textPrimary)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.subheadline)
                                .padding(.horizontal)
                        }
                        
                        // Checkout Button
                        Button(action: executeCheckout) {
                            HStack {
                                if isPlacingOrder {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.darkBackground))
                                        .padding(.trailing, 8)
                                }
                                Text(isPlacingOrder ? "Siparişiniz Alınıyor..." : "Ödemeyi Tamamla (₺\(Int(cartManager.getTotalAmount())))")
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
                        .disabled(isPlacingOrder)
                        .padding(.top, 12)
                    }
                    .padding(20)
                }
            }
            
            // Success Overlay
            if orderSuccess {
                ZStack {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 24) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(Theme.goldGradient)
                        
                        Text("Siparişiniz Alındı!")
                            .font(.system(.title2, design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Baristamız kahvenizi hazırlamaya başladı. Puanlarınız hesabınıza eklendi!")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 42)
                        
                        Button(action: {
                            cartManager.clearCart()
                            onOrderPlaced()
                        }) {
                            Text("Ana Sayfaya Dön")
                                .fontWeight(.bold)
                                .foregroundColor(Theme.darkBackground)
                                .padding()
                                .frame(width: 220)
                                .background(Theme.goldGradient)
                                .cornerRadius(12)
                        }
                    }
                    .padding(32)
                    .background(Theme.cardBackground)
                    .cornerRadius(24)
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.borderGold, lineWidth: 1.5))
                    .padding(24)
                }
                .transition(.opacity)
            }
        }
    }
    
    private func executeCheckout() {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            errorMessage = "Kullanıcı oturumu bulunamadı. Lütfen tekrar giriş yapın."
            return
        }
        
        isPlacingOrder = true
        errorMessage = ""
        
        let isUsingPoints = (paymentMethod == "Kahve Puanı")
        
        if isUsingPoints {
            if userData.points < 200 {
                errorMessage = "Yetersiz puan! Puan kullanmak için en az 200 puanınız olmalıdır."
                isPlacingOrder = false
                return
            }
        }
        
        // Find most expensive product for discount
        let discountItem = cartManager.cartItems.max(by: { $0.product.price < $1.product.price })?.product
        let discountAmount = (isUsingPoints && discountItem != nil) ? discountItem!.price : 0.0
        let baseTotal = cartManager.getTotalAmount()
        let finalTotalAmount = max(0.0, baseTotal - discountAmount)
        
        let orderItems = cartManager.cartItems.map { item -> OrderItem in
            let itemPrice = (isUsingPoints && discountItem != nil && item.product.id == discountItem!.id) ? 0.0 : item.product.price
            return OrderItem(
                productId: item.product.id,
                productName: item.product.name,
                price: itemPrice,
                quantity: item.quantity
            )
        }
        
        let order = Order(
            id: UUID().uuidString,
            userId: currentUserId,
            items: orderItems,
            totalAmount: finalTotalAmount,
            status: "PENDING",
            createdAt: NetworkTimeService.shared.getTrustedTimeMs()
        )
        
        FirestoreService.shared.placeOrder(order: order) { error in
            DispatchQueue.main.async {
                if let error = error {
                    isPlacingOrder = false
                    errorMessage = "Sipariş verilirken hata oluştu: \(error.localizedDescription)"
                } else {
                    if isUsingPoints {
                        // Deduct 200 points
                        FirestoreService.shared.updateUserPoints(uid: currentUserId, newPoints: userData.points - 200) { pointsError in
                            DispatchQueue.main.async {
                                isPlacingOrder = false
                                if let pointsError = pointsError {
                                    errorMessage = "Puan düşürülürken hata: \(pointsError.localizedDescription)"
                                } else {
                                    withAnimation {
                                        orderSuccess = true
                                    }
                                }
                            }
                        }
                    } else {
                        isPlacingOrder = false
                        withAnimation {
                            orderSuccess = true
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    CheckoutView(userData: UserHomeData(), onBack: {}, onOrderPlaced: {})
}
