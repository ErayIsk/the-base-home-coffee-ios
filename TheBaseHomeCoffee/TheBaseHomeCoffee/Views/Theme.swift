import SwiftUI

struct Theme {
    // Premium Color Palette
    static let darkBackground = Color(hex: "0D0805") // Deep coffee-bean black
    static let cardBackground = Color(hex: "1C120C") // Rich warm roasted dark brown
    static let primaryGold = Color(hex: "C68B59")    // Rich golden caramel
    static let secondaryGold = Color(hex: "E8C595")  // Soft light creamy latte
    static let accentRose = Color(hex: "D9534F")     // Elegant rose accent
    static let textPrimary = Color(hex: "F7EBE1")    // Creamy ivory white
    static let textSecondary = Color(hex: "BCA390")  // Muted coffee-ground brown
    static let borderGold = Color(hex: "3A2518")     // Thin structural dark brown
    
    // Gradient Collections
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "8A5A36"), Color(hex: "D4A373")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let goldGradient = LinearGradient(
        colors: [primaryGold, secondaryGold],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let darkGlassGradient = LinearGradient(
        colors: [Color.black.opacity(0.6), Color(hex: "1F120A").opacity(0.3)],
        startPoint: .top,
        endPoint: .bottom
    )
}

// Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 1)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Glassmorphism Frosted card
struct FrostedGlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Theme.cardBackground.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Theme.borderGold.opacity(0.5), lineWidth: 1.5)
                    )
            )
            .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func frostedGlassCard() -> some View {
        self.modifier(FrostedGlassCard())
    }
    
    func emailKeyboard() -> some View {
        #if canImport(UIKit)
        return self.keyboardType(.emailAddress)
        #else
        return self
        #endif
    }
    
    func decimalKeyboard() -> some View {
        #if canImport(UIKit)
        return self.keyboardType(.decimalPad)
        #else
        return self
        #endif
    }
    
    func disableAutocapitalize() -> some View {
        #if canImport(UIKit)
        return self.autocapitalization(.none)
        #else
        return self
        #endif
    }
}
