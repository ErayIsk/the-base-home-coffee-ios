import SwiftUI
import Combine

enum BoxState {
    case closed
    case opening
    case opened
    case alreadyOpened
    case missed
}

struct MysteryBoxView: View {
    @ObservedObject var viewModel: HomeViewModel
    var onBackToHome: () -> Void
    
    @State private var boxState: BoxState = .closed
    @State private var wonReward: String? = nil
    
    // Particles (Confetti burst)
    @State private var showSparkles = false
    
    // Pulse animation for closed box
    @State private var pulseScale: CGFloat = 1.0
    
    // Halo glow animation for opened box
    @State private var glowScale: CGFloat = 1.0
    @State private var glowAlpha: Double = 0.8
    
    // Spring pop-up scale
    @State private var rewardSpringScale: CGFloat = 0.0
    
    // Shaking offset
    @State private var shakeOffsetX: CGFloat = 0
    @State private var shakeOffsetY: CGFloat = 0
    
    // Countdown timer state
    @State private var timeRemaining: TimeInterval = 0
    @State private var isTimeSynced = NetworkTimeService.shared.isSynced
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private let rewards = [
        "+25 Puan",
        "+50 Puan",
        "+100 Puan",
        "%15 İndirim",
        "%25 İndirim",
        "Bedava Espresso"
    ]
    private let weights = [30, 25, 10, 20, 10, 5]
    
    // Helper to get start of current week's Monday in ms
    private func getStartOfCurrentWeekMonday(timestamp: Int64) -> Int64 {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        
        let components = calendar.dateComponents([.year, .month, .day, .weekday], from: date)
        guard let weekday = components.weekday else { return timestamp } // 1 = Sunday, 2 = Monday
        
        // Days to subtract to get back to Monday
        let daysToSubtract = (weekday - 2 + 7) % 7
        
        var startComponents = calendar.dateComponents([.year, .month, .day], from: date)
        if let day = startComponents.day {
            startComponents.day = day - daysToSubtract
        }
        startComponents.hour = 0
        startComponents.minute = 0
        startComponents.second = 0
        startComponents.nanosecond = 0
        
        if let startOfMonday = calendar.date(from: startComponents) {
            return Int64(startOfMonday.timeIntervalSince1970 * 1000)
        }
        return timestamp
    }
    
    private func getNextMondayStart(timestamp: Int64) -> Int64 {
        let startOfThisWeek = getStartOfCurrentWeekMonday(timestamp: timestamp)
        return startOfThisWeek + 7 * 24 * 60 * 60 * 1000
    }
    
    private func formatTimeRemaining(_ time: TimeInterval) -> String {
        if time <= 0 { return "" }
        let days = Int(time) / (24 * 3600)
        let hours = (Int(time) / 3600) % 24
        let minutes = (Int(time) / 60) % 60
        let seconds = Int(time) % 60
        if days > 0 {
            return String(format: "%d gün %02d:%02d:%02d", days, hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }
    }
    
    private func checkState() {
        let now = NetworkTimeService.shared.getTrustedTimeMs()
        let date = Date(timeIntervalSince1970: Double(now) / 1000.0)
        
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let weekday = calendar.component(.weekday, from: date) // 1 = Sunday, 2 = Monday
        let isMonday = (weekday == 2)
        
        let thisWeekMonday = getStartOfCurrentWeekMonday(timestamp: now)
        let isAlreadyOpened = viewModel.userData.lastBoxOpenTimestamp >= thisWeekMonday
        
        if boxState != .opening && boxState != .opened {
            if isAlreadyOpened {
                boxState = .alreadyOpened
            } else if !isMonday {
                boxState = .missed
            } else {
                boxState = .closed
            }
        }
        
        // Update countdown
        let nextMon = getNextMondayStart(timestamp: now)
        let diff = nextMon - now
        timeRemaining = diff > 0 ? Double(diff) / 1000.0 : 0
    }
    
    var body: some View {
        ZStack {
            // Background gradient matching Theme
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Decorative light beam gradient
            LinearGradient(
                colors: [Theme.cardBackground, Color.black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                // Top Bar
                HStack {
                    Button(action: onBackToHome) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(Theme.textPrimary)
                            .padding(12)
                            .background(Theme.cardBackground)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("Gizemli Kutu")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    // Spacer to balance navigation icon
                    Color.clear
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal)
                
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
                    
                    Text("Güvenliğiniz için gizemli kutuyu açmadan önce internet üzerinden saat doğrulaması yapılması gerekmektedir. Lütfen internete bağlı olduğunuzdan ve cihaz saat ayarlarınızın otomatik olduğundan emin olun.")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    Button(action: {
                        NetworkTimeService.shared.syncTime { _ in
                            isTimeSynced = NetworkTimeService.shared.isSynced
                            checkState()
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
                    Spacer()
                
                // Status Description Headers
                Group {
                    switch boxState {
                    case .closed:
                        VStack(spacing: 8) {
                            Text("🎁 GİZEMLİ KUTU KAPINIZDA! 🎁")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(Theme.secondaryGold)
                                .multilineTextAlignment(.center)
                            
                            Text("Her Pazartesi yenilenen gizemli kutunu aç, haftalık sürpriz hediyeni anında kazan!")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                    case .opening:
                        VStack(spacing: 8) {
                            Text("🔮 KUTU AÇILIYOR... 🔮")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(Theme.primaryGold)
                                .multilineTextAlignment(.center)
                            
                            Text("Kutudan ne çıkacak? Şansın yerinde mi?")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                    case .opened:
                        VStack(spacing: 8) {
                            Text("🎉 TEBRİKLER! 🎉")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(Theme.secondaryGold)
                                .multilineTextAlignment(.center)
                            
                            Text("Haftalık hediyeniz cüzdanınıza başarıyla eklendi!")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                    case .alreadyOpened:
                        VStack(spacing: 8) {
                            Text("⏳ BU HAFTALIK BU KADAR! ⏳")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(Theme.textPrimary)
                                .multilineTextAlignment(.center)
                            
                            Text("Yeni Gizemli Kutunun yüklenmesine kalan süre:")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                    case .missed:
                        VStack(spacing: 8) {
                            Text("⏳ SÜRE DOLDU! ⏳")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                            
                            Text("Gizemli Kutu sadece Pazartesi günleri 24 saat açıktır.")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                }
                .transition(.opacity)
                
                Spacer()
                
                // Box visual container with halo effects & particles
                ZStack {
                    // Pulsing golden glow halo when opened
                    if boxState == .opened {
                        Circle()
                            .fill(Color(hex: "FFD54F"))
                            .frame(width: 200, height: 200)
                            .scaleEffect(glowScale)
                            .opacity(glowAlpha)
                            .onAppear {
                                withAnimation(
                                    .easeInOut(duration: 1.2)
                                    .repeatForever(autoreverses: true)
                                ) {
                                    glowScale = 1.35
                                    glowAlpha = 0.15
                                }
                            }
                    }
                    
                    // Emoji Confetti Burst
                    if showSparkles {
                        Text("🎉")
                            .font(.system(size: 28))
                            .offset(x: -80, y: showSparkles ? -140 : 0)
                            .scaleEffect(showSparkles ? 1.6 : 0.4)
                            .opacity(showSparkles ? 0.0 : 1.0)
                        
                        Text("✨")
                            .font(.system(size: 32))
                            .offset(x: 80, y: showSparkles ? -180 : 0)
                            .scaleEffect(showSparkles ? 1.6 : 0.4)
                            .opacity(showSparkles ? 0.0 : 1.0)
                        
                        Text("🌟")
                            .font(.system(size: 30))
                            .offset(x: -30, y: showSparkles ? -220 : 0)
                            .scaleEffect(showSparkles ? 1.6 : 0.4)
                            .opacity(showSparkles ? 0.0 : 1.0)
                        
                        Text("🎉")
                            .font(.system(size: 28))
                            .offset(x: 60, y: showSparkles ? -150 : 0)
                            .scaleEffect(showSparkles ? 1.6 : 0.4)
                            .opacity(showSparkles ? 0.0 : 1.0)
                    }
                    
                    // Main Box sphere container
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color(hex: "FFB74D"), Color(hex: "E65100")],
                                    center: .center,
                                    startRadius: 5,
                                    endRadius: 100
                                )
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color(hex: "FFD54F"), lineWidth: 6)
                            )
                            .shadow(color: Color.black.opacity(0.5), radius: 15, x: 0, y: 10)
                        
                        // Box emoji based on state
                        Text(emojiForState)
                            .font(.system(size: boxState == .opened ? 80 : 100))
                    }
                    .frame(width: 220, height: 220)
                    .offset(
                        x: boxState == .opening ? shakeOffsetX : 0,
                        y: boxState == .opening ? shakeOffsetY : 0
                    )
                    .scaleEffect(boxState == .closed ? pulseScale : 1.0)
                    .onAppear {
                        if boxState == .closed {
                            withAnimation(
                                .easeInOut(duration: 1.0)
                                .repeatForever(autoreverses: true)
                            ) {
                                pulseScale = 1.08
                            }
                        }
                    }
                }
                .frame(height: 260)
                
                Spacer()
                
                // Action section
                Group {
                    switch boxState {
                    case .closed:
                        Button(action: openBoxTriggered) {
                            Text("GİZEMLİ KUTUYU AÇ")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Theme.secondaryGold)
                                .cornerRadius(27)
                                .shadow(color: Theme.secondaryGold.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 32)
                        
                    case .opening:
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                            .scaleEffect(1.5)
                            .frame(height: 54)
                        
                    case .opened:
                        VStack(spacing: 16) {
                            VStack(spacing: 8) {
                                Text("🎁 KAZANILAN HEDİYE 🎁")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.cardBackground)
                                    .tracking(1.5)
                                
                                Text(wonReward ?? "")
                                    .font(.title)
                                    .fontWeight(.black)
                                    .foregroundColor(Theme.cardBackground)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity)
                            .background(Theme.primaryGold)
                            .cornerRadius(16)
                            .shadow(radius: 8)
                            .scaleEffect(rewardSpringScale)
                            .onAppear {
                                withAnimation(
                                    .spring(response: 0.6, dampingFraction: 0.6, blendDuration: 0)
                                ) {
                                    rewardSpringScale = 1.0
                                }
                            }
                            
                            Button(action: onBackToHome) {
                                Text("Ana Sayfaya Dön")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 24)
                                    .background(Theme.cardBackground)
                                    .cornerRadius(20)
                            }
                        }
                        .padding(.horizontal, 32)
                        
                    case .alreadyOpened:
                        VStack(spacing: 12) {
                            Text(formatTimeRemaining(timeRemaining))
                                .font(.system(size: 32, weight: .black, design: .monospaced))
                                .foregroundColor(Theme.secondaryGold)
                            
                            Text("Bu haftaki ödülünüz: \(viewModel.userData.boxReward)")
                                .font(.body)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.textPrimary)
                            
                            Text("Gelecek Pazartesi yeni bir kutu seni bekliyor olacak!")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(Theme.cardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, 32)
                        
                    case .missed:
                        VStack(spacing: 12) {
                            Text(formatTimeRemaining(timeRemaining))
                                .font(.system(size: 32, weight: .black, design: .monospaced))
                                .foregroundColor(Theme.secondaryGold)
                            
                            Text("Kutuyu açma süreniz doldu veya bugün Pazartesi değil!")
                                .font(.body)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.textPrimary)
                                .multilineTextAlignment(.center)
                            
                            Text("Gelecek Pazartesi 24 saat boyunca tekrar deneyebilirsiniz.")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(Theme.cardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, 32)
                    }
                }
                
                Spacer()
                }
            }
        }
        .onAppear {
            isTimeSynced = NetworkTimeService.shared.isSynced
            if !isTimeSynced {
                NetworkTimeService.shared.syncTime { _ in
                    isTimeSynced = NetworkTimeService.shared.isSynced
                    checkState()
                }
            }
            checkState()
        }
        .onReceive(timer) { _ in
            isTimeSynced = NetworkTimeService.shared.isSynced
            checkState()
        }
    }
    
    private var emojiForState: String {
        switch boxState {
        case .closed, .opening:
            return "📦"
        case .opened:
            return "✨🎁✨"
        case .alreadyOpened:
            return "✨🔓✨"
        case .missed:
            return "⏳📦"
        }
    }
    
    private func openBoxTriggered() {
        withAnimation {
            boxState = .opening
        }
        
        // Start particle/sparkle animation configuration asynchronously
        showSparkles = false
        
        // Shaking loop
        Task {
            let startTime = Date()
            while Date().timeIntervalSince(startTime) < 2.0 {
                try? await Task.sleep(nanoseconds: 50_000_000) // 50ms
                shakeOffsetX = CGFloat.random(in: -16...16)
                shakeOffsetY = CGFloat.random(in: -16...16)
            }
            shakeOffsetX = 0
            shakeOffsetY = 0
            
            // Weighted selection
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
            wonReward = reward
            viewModel.saveBoxReward(reward: reward)
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6, blendDuration: 0)) {
                boxState = .opened
            }
            
            // Confetti burst animation
            withAnimation(.easeOut(duration: 2.0)) {
                showSparkles = true
            }
        }
    }
}
