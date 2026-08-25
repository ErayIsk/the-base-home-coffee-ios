import SwiftUI
import CoreImage.CIFilterBuiltins
import FirebaseAuth
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif


struct WalletView: View {
    let userData: UserHomeData
    var onBack: () -> Void
    
    @State private var orders: [Order] = []
    @State private var isLoadingOrders = false
    @State private var ordersError = ""
    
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
                    
                    Text("Cüzdanım")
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
                        // Digital Loyalty Card (Premium)
                        VStack(spacing: 20) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("THE BASE HOME COFFEE")
                                        .font(.system(.subheadline, design: .serif))
                                        .fontWeight(.bold)
                                        .foregroundColor(Theme.darkBackground.opacity(0.8))
                                    Text("Loyalty Card")
                                        .font(.caption)
                                        .foregroundColor(Theme.darkBackground.opacity(0.6))
                                }
                                Spacer()
                                Image(systemName: "cup.and.saucer.fill")
                                    .font(.title2)
                                    .foregroundColor(Theme.darkBackground)
                            }
                            
                            Spacer().frame(height: 12)
                            
                            // Real QR Code Generator representation of User ID
                            if let currentUid = Auth.auth().currentUser?.uid {
                                #if canImport(UIKit)
                                Image(uiImage: generateQRCode(from: currentUid))
                                    .interpolation(.none)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 140, height: 140)
                                    .padding(8)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.15), radius: 4)
                                #elseif canImport(AppKit)
                                Image(nsImage: generateQRCode(from: currentUid))
                                    .interpolation(.none)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 140, height: 140)
                                    .padding(8)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.15), radius: 4)
                                #else
                                Image(systemName: "qrcode")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 140, height: 140)
                                    .padding(8)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.15), radius: 4)
                                #endif
                            }
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(userData.fullName)
                                        .font(.headline)
                                        .bold()
                                        .foregroundColor(Theme.darkBackground)
                                    Text("Kahve Puanı")
                                        .font(.caption)
                                        .foregroundColor(Theme.darkBackground.opacity(0.7))
                                }
                                Spacer()
                                Text("\(userData.points) PTS")
                                    .font(.title2)
                                    .fontWeight(.black)
                                    .foregroundColor(Theme.darkBackground)
                            }
                        }
                        .padding(24)
                        .background(Theme.goldGradient)
                        .cornerRadius(24)
                        .shadow(color: Theme.primaryGold.opacity(0.3), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 20)
                        
                        // Active gifts / rewards from wheel
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Çark Hediyeleriniz")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                                .padding(.horizontal, 20)
                            
                            if userData.gifts.isEmpty {
                                Text("Henüz kazanılmış çark hediyeniz yok.")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                                    .padding(.horizontal, 20)
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(userData.gifts, id: \.self) { gift in
                                            HStack(spacing: 8) {
                                                Text("🎁")
                                                Text(gift)
                                                    .font(.subheadline)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(Theme.textPrimary)
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(Theme.cardBackground)
                                            .cornerRadius(12)
                                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1.5))
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        
                        // Past Orders
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Geçmiş Siparişlerim")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                                .padding(.horizontal, 20)
                            
                            if isLoadingOrders {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            } else if !ordersError.isEmpty {
                                Text("Siparişler yüklenirken hata oluştu.")
                                    .foregroundColor(.red)
                                    .padding(.horizontal, 20)
                            } else if orders.isEmpty {
                                Text("Henüz geçmiş siparişiniz bulunmamaktadır.")
                                    .font(.subheadline)
                                    .foregroundColor(Theme.textSecondary)
                                    .padding(.horizontal, 20)
                            } else {
                                LazyVStack(spacing: 12) {
                                    ForEach(orders) { order in
                                        OrderHistoryRow(order: order)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.vertical, 16)
                }
            }
        }
        .onAppear {
            fetchUserOrders()
        }
    }
    
    private func fetchUserOrders() {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        isLoadingOrders = true
        ordersError = ""
        
        FirestoreService.shared.getUserOrders(userId: currentUid) { result in
            DispatchQueue.main.async {
                isLoadingOrders = false
                switch result {
                case .success(let fetchedOrders):
                    self.orders = fetchedOrders
                case .failure(let error):
                    self.ordersError = error.localizedDescription
                }
            }
        }
    }
    
    // CoreImage QR Code Generator
    #if canImport(UIKit)
    private func generateQRCode(from string: String) -> UIImage {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        
        if let outputImage = filter.outputImage {
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            let scaledImage = outputImage.transformed(by: transform)
            if let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) {
                return UIImage(cgImage: cgImage)
            }
        }
        return UIImage(systemName: "qrcode") ?? UIImage()
    }
    #elseif canImport(AppKit)
    private func generateQRCode(from string: String) -> NSImage {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        
        if let outputImage = filter.outputImage {
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            let scaledImage = outputImage.transformed(by: transform)
            if let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) {
                return NSImage(cgImage: cgImage, size: .zero)
            }
        }
        return NSImage(systemSymbolName: "qrcode", accessibilityDescription: nil) ?? NSImage()
    }
    #endif
}

struct OrderHistoryRow: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(formatDate(order.createdAt))
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text(order.status)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(order.status).opacity(0.15))
                    .foregroundColor(statusColor(order.status))
                    .cornerRadius(6)
            }
            
            ForEach(order.items) { item in
                HStack {
                    Text("\(item.quantity)x \(item.productName)")
                        .font(.subheadline)
                        .foregroundColor(Theme.textPrimary)
                    Spacer()
                    Text("₺\(Int(item.price * Double(item.quantity)))")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                }
            }
            
            Divider()
                .background(Theme.borderGold)
            
            HStack {
                Text("Toplam Ödenen")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text("₺\(Int(order.totalAmount))")
                    .font(.subheadline)
                    .fontWeight(.black)
                    .foregroundColor(Theme.secondaryGold)
            }
        }
        .padding()
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1))
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
    
    private func statusColor(_ status: String) -> Color {
        switch status {
        case "PENDING":
            return .orange
        case "PREPARING":
            return .blue
        case "READY":
            return .green
        case "COMPLETED":
            return Theme.primaryGold
        case "CANCELLED":
            return .red
        default:
            return Theme.textSecondary
        }
    }
}

#Preview {
    WalletView(userData: UserHomeData(fullName: "Ahmet Yılmaz", points: 120, gifts: ["Latte"]), onBack: {})
}
