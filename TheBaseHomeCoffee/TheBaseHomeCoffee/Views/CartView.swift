import SwiftUI
#if canImport(UIKit)
import UIKit
#endif



struct CartView: View {
    @ObservedObject var cartManager = CartManager.shared
    
    var onBack: () -> Void
    var onNavigateToCheckout: () -> Void
    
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
                    
                    Text("Sepetim")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    if !cartManager.cartItems.isEmpty {
                        Button(action: {
                            cartManager.clearCart()
                        }) {
                            Image(systemName: "trash.fill")
                                .foregroundColor(.red)
                        }
                    } else {
                        Spacer().frame(width: 44)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                if cartManager.cartItems.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "cart.badge.minus")
                            .font(.system(size: 64))
                            .foregroundColor(Theme.textSecondary.opacity(0.3))
                        
                        Text("Sepetiniz Boş")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Menüden lezzetli kahveler seçip sepetinize ekleyebilirsiniz.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(cartManager.cartItems) { item in
                                CartItemCardView(item: item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    }
                    
                    // Summary and checkout action at bottom
                    VStack(spacing: 16) {
                        HStack {
                            Text("Toplam Tutar")
                                .font(.headline)
                                .foregroundColor(Theme.textSecondary)
                            Spacer()
                            Text("₺\(Int(cartManager.getTotalAmount()))")
                                .font(.title2)
                                .fontWeight(.black)
                                .foregroundColor(Theme.secondaryGold)
                        }
                        .padding(.horizontal, 4)
                        
                        Button(action: onNavigateToCheckout) {
                            HStack {
                                Text("Siparişi Tamamla")
                                    .fontWeight(.bold)
                                Spacer()
                                Image(systemName: "arrow.right")
                            }
                            .font(.headline)
                            .foregroundColor(Theme.darkBackground)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Theme.goldGradient)
                            .cornerRadius(16)
                            .shadow(color: Theme.primaryGold.opacity(0.3), radius: 6, x: 0, y: 3)
                        }
                    }
                    .padding(24)
                    .background(Theme.cardBackground)
                    #if canImport(UIKit)
                    .cornerRadius(24, corners: [.topLeft, .topRight])
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Theme.borderGold, lineWidth: 1.5)
                            .clipShape(RoundedCornerShape(radius: 24, corners: [.topLeft, .topRight]))
                    )
                    #else
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Theme.borderGold, lineWidth: 1.5)
                    )
                    #endif
                }
            }
        }
    }
}

struct CartItemCardView: View {
    let item: CartItem
    @ObservedObject var cartManager = CartManager.shared
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Theme.darkBackground
                    .frame(width: 64, height: 64)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                
                Image(systemName: "cup.and.saucer.fill")
                    .font(.title3)
                    .foregroundColor(Theme.primaryGold)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.name)
                    .font(.headline)
                    .bold()
                    .foregroundColor(Theme.textPrimary)
                
                Text("₺\(Int(item.product.price)) adet")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: {
                    cartManager.updateQuantity(productId: item.product.id, quantity: item.quantity - 1)
                }) {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                        .padding(8)
                        .background(Theme.borderGold)
                        .cornerRadius(6)
                }
                
                Text("\(item.quantity)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                    .frame(minWidth: 24)
                
                Button(action: {
                    cartManager.updateQuantity(productId: item.product.id, quantity: item.quantity + 1)
                }) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Theme.darkBackground)
                        .padding(8)
                        .background(Theme.goldGradient)
                        .cornerRadius(6)
                }
            }
        }
        .padding()
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.borderGold, lineWidth: 1)
        )
    }
}

// SwiftUI RoundedCorner Helper
#if canImport(UIKit)
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCornerShape(radius: radius, corners: corners))
    }
}

struct RoundedCornerShape: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
#endif

#Preview {
    CartView(onBack: {}, onNavigateToCheckout: {})
}
