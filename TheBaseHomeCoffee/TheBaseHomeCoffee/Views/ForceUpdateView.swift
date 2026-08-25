import SwiftUI

struct ForceUpdateView: View {
    let storeUrl: String
    
    var body: some View {
        ZStack {
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Glowing coffee tone
            RadialGradient(
                colors: [Color(hex: "2D180F").opacity(0.4), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                // Icon / Mascot placeholder styled elegantly
                VStack(spacing: 16) {
                    Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(Theme.goldGradient)
                        .shadow(color: Theme.primaryGold.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Text("The Base Home Coffee")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                }
                
                VStack(spacing: 16) {
                    Text("Güncelleme Gerekli")
                        .font(.system(.title, design: .serif))
                        .fontWeight(.heavy)
                        .foregroundColor(Theme.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Uygulamanın bu sürümünde kritik hatalar bulundu. Devam edebilmek için lütfen uygulamayı güncelleyin.")
                        .font(.body)
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 24)
                }
                .padding(24)
                .background(Theme.cardBackground.opacity(0.6))
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Theme.borderGold.opacity(0.6), lineWidth: 1.5)
                )
                .padding(.horizontal, 24)
                
                Spacer()
                
                Button(action: openAppStore) {
                    Text("Güncelle")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.darkBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.goldGradient)
                        .cornerRadius(12)
                        .shadow(color: Theme.primaryGold.opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }
    
    private func openAppStore() {
        guard let url = URL(string: storeUrl) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

#Preview {
    ForceUpdateView(storeUrl: "https://apps.apple.com")
}
