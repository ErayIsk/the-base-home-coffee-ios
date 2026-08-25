import SwiftUI
import Combine

struct WheelOfFortuneView: View {
    @ObservedObject var viewModel: HomeViewModel
    var onBack: () -> Void
    
    let rewards = [
        "Bedava Filtre", // Low
        "Pas",           // Normal
        "%20 İndirim",   // Normal
        "+50 Puan",      // Normal
        "%10 İndirim",   // Normal
        "%50 İndirim",   // Low
        "+10 Puan",      // Normal
        "Çikolata Bar",  // Normal
        "Bedava Tatlı",  // Low
        "Pas"            // Normal
    ]
    
    let weights = [
        2,  // Bedava Filtre (Low)
        12, // Pas (Normal)
        12, // %20 İndirim (Normal)
        12, // +50 Puan (Normal)
        12, // %10 İndirim (Normal)
        2,  // %50 İndirim (Low)
        12, // +10 Puan (Normal)
        12, // Çikolata Bar (Normal)
        2,  // Bedava Tatlı (Low)
        12  // Pas (Normal)
    ]
    
    let sliceColors = [
        Color(hex: "3E2723"), // Dark Chocolate
        Color(hex: "8D6E63"), // Latte Brown
        Color(hex: "D84315"), // Warm Caramel Orange
        Color(hex: "FFB300")  // Golden Yellow
    ]
    
    let sliceTextColors = [
        Color(hex: "FFF3E0"), // Cream text
        Color(hex: "FFF3E0"), // Cream text
        Color(hex: "FFF3E0"), // Cream text
        Color(hex: "3E2723")  // Dark chocolate text
    ]
    
    @State private var isSpinning = false
    @State private var rotationDegree = 0.0
    @State private var wonReward: String? = nil
    
    @State private var timeRemaining: TimeInterval = 0
    @State private var isTimeSynced = NetworkTimeService.shared.isSynced
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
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
                    
                    Text("Şans Çarkı")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                if !isTimeSynced {
                    Spacer()
                    
                    Image(systemName: "clock.badge.exclamationmark")
                        .font(.system(size: 64))
                        .foregroundColor(Theme.primaryGold)
                        .padding(.bottom, 12)
                    
                    Text("Cihaz Saati Doğrulanamadı")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("Güvenliğiniz için çark çevirmeden önce internet üzerinden saat doğrulaması yapılması gerekmektedir. Lütfen internete bağlı olduğunuzdan ve cihaz saat ayarlarınızın otomatik olduğundan emin olun.")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    Button(action: {
                        NetworkTimeService.shared.syncTime { _ in
                            isTimeSynced = NetworkTimeService.shared.isSynced
                            updateTimeRemaining()
                        }
                    }) {
                        Text("Yeniden Dene")
                            .fontWeight(.bold)
                            .foregroundColor(Theme.darkBackground)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Theme.primaryGold)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 48)
                    .padding(.top, 12)
                    
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        let isCooldown = timeRemaining > 0
                        
                        if isCooldown && !isSpinning {
                            // Already spun message
                            VStack(spacing: 8) {
                                Text("⏳ YENİ HAK KAZANMAK İÇİN KALAN SÜRE")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.textSecondary)
                                    .tracking(1.0)
                                
                                Text(formatTimeRemaining(timeRemaining))
                                    .font(.system(size: 32, weight: .black, design: .rounded))
                                    .foregroundStyle(Theme.goldGradient)
                                    .padding(.top, 4)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.cardBackground)
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: 1.5))
                            .padding(.horizontal, 20)
                        } else {
                            VStack(spacing: 4) {
                                Text("🎡 ŞANS ÇARKINI ÇEVİR! 🎡")
                                    .font(.title3)
                                    .fontWeight(.black)
                                    .foregroundColor(Theme.textPrimary)
                                
                                Text("Şansını dene, sürpriz hediyeyi kap!")
                                    .font(.caption)
                                    .foregroundColor(Theme.textSecondary)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Indicator
                        Image(systemName: "triangle.fill")
                            .font(.title)
                            .foregroundColor(Theme.primaryGold)
                            .rotationEffect(.degrees(180))
                            .offset(y: 10)
                            .zIndex(10)
                        
                        // Spin Wheel Container
                        ZStack {
                            Circle()
                                .fill(Color(hex: "2D180F").opacity(0.6))
                                .blur(radius: 20)
                            
                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Theme.primaryGold, Color(hex: "FFD54F"), Theme.primaryGold],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 6
                                )
                                .background(Circle().fill(Theme.darkBackground))
                                .shadow(color: Theme.primaryGold.opacity(0.4), radius: 15)
                            
                            ZStack {
                                ForEach(0..<rewards.count, id: \.self) { i in
                                    let startAngle = Double(i) * (360.0 / Double(rewards.count))
                                    let endAngle = Double(i + 1) * (360.0 / Double(rewards.count))
                                    let sliceColor = sliceColors[i % sliceColors.count]
                                    
                                    WheelSector(
                                        startAngle: .degrees(startAngle),
                                        endAngle: .degrees(endAngle)
                                    )
                                    .fill(sliceColor)
                                    
                                    WheelSector(
                                        startAngle: .degrees(startAngle),
                                        endAngle: .degrees(endAngle)
                                    )
                                    .stroke(Color.black.opacity(0.15), lineWidth: 1.5)
                                }
                                
                                ForEach(0..<rewards.count, id: \.self) { i in
                                    let sliceAngle = 360.0 / Double(rewards.count)
                                    let midAngle = Double(i) * sliceAngle + (sliceAngle / 2.0)
                                    let textColor = sliceTextColors[i % sliceTextColors.count]
                                    let isLeftHalf = midAngle > 90 && midAngle <= 270
                                    
                                    HStack {
                                        Spacer()
                                        Text(rewards[i])
                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                            .foregroundColor(textColor)
                                            .shadow(color: Color.black.opacity(0.3), radius: 1, x: 0, y: 1)
                                            .rotationEffect(isLeftHalf ? .degrees(180) : .degrees(0))
                                            .padding(.trailing, 25)
                                    }
                                    .frame(width: 300, height: 300)
                                    .rotationEffect(.degrees(midAngle))
                                }
                            }
                            .rotationEffect(.degrees(rotationDegree))
                            
                            ForEach(0..<20) { j in
                                let angle = Double(j) * (360.0 / 20.0)
                                let radius: CGFloat = 144
                                Circle()
                                    .fill(j % 2 == 0 ? Color(hex: "FFD54F") : Color.white)
                                    .frame(width: 6, height: 6)
                                    .shadow(color: Color(hex: "FFD54F"), radius: 2)
                                    .offset(x: radius)
                                    .rotationEffect(.degrees(angle))
                            }
                            
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.12), Color.clear],
                                        startPoint: .top,
                                        endPoint: .center
                                    )
                                )
                                .padding(6)
                            
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "FFF3E0"), Color(hex: "D7CCC8")],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 48, height: 48)
                                .shadow(color: Color.black.opacity(0.4), radius: 5, x: 0, y: 2)
                                .overlay(
                                    Circle()
                                        .stroke(Theme.primaryGold, lineWidth: 2)
                                )
                                .overlay(
                                    Image(systemName: "cup.and.saucer.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(Color(hex: "3E2723"))
                                )
                        }
                        .frame(width: 300, height: 300)
                        .opacity(timeRemaining <= 0 || isSpinning ? 1.0 : 0.5)
                        .padding(.vertical, 10)
                        
                        // Spin Button
                        Button(action: spinWheel) {
                            Text(isSpinning ? "DÖNÜYOR..." : (timeRemaining > 0 ? "YARIN TEKRAR DENEYİN" : "ÇARKI ÇEVİR"))
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.darkBackground)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(timeRemaining <= 0 && !isSpinning ? Theme.goldGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing))
                                .cornerRadius(16)
                                .shadow(color: timeRemaining <= 0 && !isSpinning ? Theme.primaryGold.opacity(0.3) : Color.clear, radius: 6, x: 0, y: 3)
                        }
                        .disabled(isSpinning || timeRemaining > 0)
                        .padding(.horizontal, 32)
                        
                        // Reward display Card
                        let activeReward = isSpinning ? nil : (wonReward ?? (timeRemaining > 0 && viewModel.userData.hasSpunWheel ? viewModel.userData.wheelReward : nil))
                        
                        if let reward = activeReward, !reward.isEmpty {
                            let isFail = reward == "Pas"
                            
                            VStack(spacing: 8) {
                                Text(isFail ? "😔 BİR DAHAKİ SEFERE 😔" : (wonReward != nil ? "🎉 TEBRİKLER! 🎉" : "🎁 KAZANDIĞINIZ HEDİYE 🎁"))
                                    .font(.headline)
                                    .fontWeight(.heavy)
                                    .foregroundColor(isFail ? Theme.textSecondary : Theme.darkBackground)
                                
                                Text(isFail ? "Ah be! Pas geçtiniz. Şansınızı başka zaman deneyin." : "\(reward) kazandınız!")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(isFail ? Theme.textSecondary.opacity(0.8) : Theme.darkBackground)
                                    .multilineTextAlignment(.center)
                                
                                if !isFail && !reward.contains("Puan") {
                                    Text("Hediyeniz cüzdanınıza eklendi, 24 saat geçerlidir.")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Theme.darkBackground.opacity(0.8))
                                        .multilineTextAlignment(.center)
                                        .padding(.top, 2)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                Group {
                                    if isFail {
                                        Theme.cardBackground
                                    } else {
                                        Theme.goldGradient
                                    }
                                }
                            )
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.borderGold, lineWidth: isFail ? 1.5 : 0))
                            .padding(.horizontal, 32)
                            .padding(.bottom, 24)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.vertical, 16)
                }
                }
            }
        }
        .onAppear {
            isTimeSynced = NetworkTimeService.shared.isSynced
            if !isTimeSynced {
                NetworkTimeService.shared.syncTime { _ in
                    isTimeSynced = NetworkTimeService.shared.isSynced
                    updateTimeRemaining()
                }
            }
            updateTimeRemaining()
        }
        .onReceive(timer) { _ in
            isTimeSynced = NetworkTimeService.shared.isSynced
            updateTimeRemaining()
        }
    }
    
    private func updateTimeRemaining() {
        let lastSpin = viewModel.userData.lastSpinTimestamp
        let now = NetworkTimeService.shared.getTrustedTimeMs()
        let twentyFourHours: Int64 = 24 * 60 * 60 * 1000
        let diff = now - lastSpin
        if diff < twentyFourHours {
            timeRemaining = Double(twentyFourHours - diff) / 1000.0
        } else {
            timeRemaining = 0
        }
    }
    
    private func formatTimeRemaining(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    private func spinWheel() {
        guard !isSpinning, timeRemaining <= 0 else { return }
        
        isSpinning = true
        wonReward = nil
        
        // Weighted selection logic
        let totalWeight = weights.reduce(0, +)
        var randomWeight = Int.random(in: 0..<totalWeight)
        var winningIndex = 0
        for i in 0..<rewards.count {
            randomWeight -= weights[i]
            if randomWeight < 0 {
                winningIndex = i
                break
            }
        }
        
        let reward = rewards[winningIndex]
        
        // Save to Firestore IMMEDIATELY (prevents force-quit replay exploit)
        viewModel.lockAndSaveWheelReward(reward: reward) { error in
            if let error = error {
                DispatchQueue.main.async {
                    self.isSpinning = false
                }
                print("Error pre-saving wheel reward: \(error.localizedDescription)")
                return
            }
            
            // Trigger animation on successful save
            DispatchQueue.main.async {
                let sliceAngle = 360.0 / Double(rewards.count)
                let targetAngle = 270.0 - (Double(winningIndex) * sliceAngle + (sliceAngle / 2.0))
                let extraSpins = 360.0 * 6 // 6 full rotations
                
                let normalizedTarget = targetAngle.truncatingRemainder(dividingBy: 360.0)
                let currentMod = rotationDegree.truncatingRemainder(dividingBy: 360.0)
                var diff = normalizedTarget - currentMod
                if diff < 0 { diff += 360.0 }
                
                let finalDegree = rotationDegree + extraSpins + diff
                
                withAnimation(.timingCurve(0.1, 0.9, 0.1, 1.0, duration: 5.5)) {
                    rotationDegree = finalDegree
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) {
                    isSpinning = false
                    wonReward = reward
                }
            }
        }
    }
}

struct WheelSector: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    WheelOfFortuneView(viewModel: HomeViewModel(), onBack: {})
}
