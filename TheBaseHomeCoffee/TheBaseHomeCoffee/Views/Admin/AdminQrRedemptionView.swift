import SwiftUI
import AVFoundation
import FirebaseFirestore
import FirebaseAuth

struct AdminQrRedemptionView: View {
    var onBack: () -> Void
    
    @State private var scanResult: String? = nil
    @State private var isScanning = true
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var successMessage = ""
    @State private var scannedReward: UserReward? = nil
    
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
                    
                    Text("QR Hediye Kullanımı")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground.opacity(0.8))
                
                if isScanning {
                    VStack(spacing: 24) {
                        Text("Kullanıcının ödül QR kodunu tarayın")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .padding(.top, 16)
                        
                        // Scanner Area
                        ZStack {
                            ScannerView { code in
                                handleScannedCode(code)
                            }
                            .frame(width: 280, height: 280)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Theme.borderGold, lineWidth: 3)
                            )
                            
                            // Target Finder overlays
                            Image(systemName: "viewfinder")
                                .font(.system(size: 320, weight: .ultraLight))
                                .foregroundColor(Theme.primaryGold.opacity(0.5))
                        }
                        .padding(.vertical, 12)
                        
                        Spacer()
                    }
                } else {
                    // Display scanned reward details
                    ScrollView {
                        VStack(spacing: 20) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                                    .padding(.top, 40)
                            } else if !errorMessage.isEmpty {
                                ErrorCard(message: errorMessage) {
                                    resetScanner()
                                }
                            } else if let reward = scannedReward {
                                RewardRedemptionDetailsCard(
                                    reward: reward,
                                    successMessage: successMessage,
                                    onRedeem: {
                                        redeemReward(rewardId: reward.rewardId)
                                    },
                                    onReset: {
                                        resetScanner()
                                    }
                                )
                            }
                        }
                        .padding(24)
                    }
                }
            }
        }
    }
    
    private func handleScannedCode(_ code: String) {
        guard isScanning else { return }
        
        // Stop scanning
        isScanning = false
        scanResult = code
        isLoading = true
        errorMessage = ""
        successMessage = ""
        scannedReward = nil
        
        // Query database
        FirestoreService.shared.getRewardDetails(rewardId: code) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let reward):
                    self.scannedReward = reward
                case .failure(let error):
                    self.errorMessage = "Hediye sorgulanırken hata oluştu:\n\(error.localizedDescription)"
                }
            }
        }
    }
    
    private func redeemReward(rewardId: String) {
        guard let adminId = Auth.auth().currentUser?.uid else {
            errorMessage = "Kasiyer oturumu bulunamadı."
            return
        }
        
        isLoading = true
        FirestoreService.shared.redeemReward(rewardId: rewardId, adminId: adminId) { error in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    self.errorMessage = "Hediye kullanılırken hata oluştu: \(error.localizedDescription)"
                } else {
                    self.successMessage = "HEDİYE BAŞARIYLA KULLANILDI! ☕"
                    // Refresh scanned details locally
                    if var reward = self.scannedReward {
                        reward.used = true
                        reward.status = "used"
                        self.scannedReward = reward
                    }
                }
            }
        }
    }
    
    private func resetScanner() {
        scanResult = nil
        scannedReward = nil
        errorMessage = ""
        successMessage = ""
        isScanning = true
    }
}

struct ErrorCard: View {
    let message: String
    var onScanAgain: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "xmark.shield.fill")
                .font(.system(size: 64))
                .foregroundColor(Theme.accentRose)
            
            Text("Geçersiz veya Hatalı Kod")
                .font(.title3)
                .bold()
                .foregroundColor(Theme.textPrimary)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
            
            Button(action: onScanAgain) {
                Text("YENİDEN TARAT")
                    .font(.headline)
                    .bold()
                    .foregroundColor(Theme.darkBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.goldGradient)
                    .cornerRadius(12)
            }
            .padding(.top, 8)
        }
        .padding(24)
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.borderGold, lineWidth: 1.5))
        .padding(.top, 30)
    }
}

struct RewardRedemptionDetailsCard: View {
    let reward: UserReward
    let successMessage: String
    var onRedeem: () -> Void
    var onReset: () -> Void
    
    var isExpired: Bool {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return reward.expiresAt < now
    }
    
    var canRedeem: Bool {
        return !reward.used && (reward.status == "pending" || reward.status == "active") && !isExpired
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Success Message overlay
            if !successMessage.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.largeTitle)
                        .foregroundColor(.green)
                    Text(successMessage)
                        .font(.headline)
                        .fontWeight(.heavy)
                        .foregroundColor(.green)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green.opacity(0.15))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.green.opacity(0.3), lineWidth: 1))
            }
            
            // Icon
            Text(reward.used ? "🔒" : (isExpired ? "⏳" : "🎁"))
                .font(.system(size: 64))
                .padding(12)
                .background(Theme.darkBackground)
                .clipShape(Circle())
                .overlay(Circle().stroke(reward.used ? Color.red : (isExpired ? Color.gray : Theme.borderGold), lineWidth: 2))
            
            // Title
            VStack(spacing: 4) {
                Text(reward.rewardTitle)
                    .font(.title2)
                    .fontWeight(.black)
                    .foregroundColor(Theme.textPrimary)
                
                Text(reward.rewardDescription)
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
            }
            
            // Details Table
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Kullanıcı:")
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    Text(reward.userName)
                        .bold()
                        .foregroundColor(Theme.textPrimary)
                }
                
                HStack {
                    Text("Ödül Kaynağı:")
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    Text(formatSource(reward.sourceType))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.textPrimary)
                }
                
                HStack {
                    Text("Kazanım Tarihi:")
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    Text(formatDate(reward.createdAt))
                        .foregroundColor(Theme.textPrimary)
                }
                
                HStack {
                    Text("Son Kullanım:")
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    Text(formatDate(reward.expiresAt))
                        .foregroundColor(isExpired ? .red : Theme.textPrimary)
                }
                
                HStack {
                    Text("Durum:")
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    if reward.status == "used" || reward.used {
                        Text("KULLANILDI")
                            .bold()
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.15))
                            .cornerRadius(6)
                    } else if reward.status == "cancelled" {
                        Text("İPTAL EDİLDİ")
                            .bold()
                            .foregroundColor(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(6)
                    } else if isExpired {
                        Text("SÜRESİ DOLMUŞ")
                            .bold()
                            .foregroundColor(.gray)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.gray.opacity(0.15))
                            .cornerRadius(6)
                    } else {
                        Text("BEKLİYOR / AKTİF")
                            .bold()
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.15))
                            .cornerRadius(6)
                    }
                }
            }
            .padding()
            .background(Theme.darkBackground.opacity(0.4))
            .cornerRadius(12)
            
            // Warnings
            if reward.status == "used" || reward.used {
                Text("⚠️ Bu hediye daha önce kullanılmış.")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            } else if reward.status == "cancelled" {
                Text("⚠️ Bu hediye iptal edilmiş.")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.orange)
                    .multilineTextAlignment(.center)
            } else if isExpired {
                Text("⚠️ Bu hediyenin kullanım süresi dolmuş.")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            
            // Buttons
            VStack(spacing: 12) {
                if canRedeem {
                    Button(action: onRedeem) {
                        Text("HEDİYEYİ KULLAN")
                            .font(.headline)
                            .bold()
                            .foregroundColor(Theme.darkBackground)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.goldGradient)
                            .cornerRadius(12)
                            .shadow(color: Theme.primaryGold.opacity(0.3), radius: 8)
                    }
                }
                
                Button(action: onReset) {
                    Text(canRedeem ? "İPTAL ET / YENİDEN TARAT" : "YENİ TARAMA YAP")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.primaryGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Theme.cardBackground.opacity(0.5))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                }
            }
            .padding(.top, 8)
        }
        .padding(24)
        .background(Theme.cardBackground.opacity(0.6))
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(reward.used ? Color.red.opacity(0.5) : (isExpired ? Color.gray.opacity(0.5) : Theme.borderGold), lineWidth: 1.5))
    }
    
    private func formatSource(_ type: String) -> String {
        switch type {
        case "wheel": return "🎡 Şans Çarkı"
        case "mysteryBox": return "📦 Gizemli Kutu"
        case "adminGift": return "🎁 Özel Yönetici Hediyesi"
        case "campaign": return "✉️ Kampanya"
        default: return type
        }
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: date)
    }
}

struct ScannerView: UIViewControllerRepresentable {
    var didFindCode: (String) -> Void
    
    func makeUIViewController(context: Context) -> ScannerViewController {
        let controller = ScannerViewController()
        controller.delegate = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(didFindCode: didFindCode)
    }
    
    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var didFindCode: (String) -> Void
        
        init(didFindCode: @escaping (String) -> Void) {
            self.didFindCode = didFindCode
        }
        
        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            if let metadataObject = metadataObjects.first {
                guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
                guard let stringValue = readableObject.stringValue else { return }
                AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
                didFindCode(stringValue)
            }
        }
    }
}

class ScannerViewController: UIViewController {
    var captureSession: AVCaptureSession!
    var previewLayer: AVCaptureVideoPreviewLayer!
    weak var delegate: AVCaptureMetadataOutputObjectsDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor.black
        captureSession = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }
        
        if (captureSession.canAddInput(videoInput)) {
            captureSession.addInput(videoInput)
        } else {
            return
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if (captureSession.canAddOutput(metadataOutput)) {
            captureSession.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(delegate, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            return
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        DispatchQueue.global(qos: .background).async {
            self.captureSession.startRunning()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if (captureSession?.isRunning == false) {
            DispatchQueue.global(qos: .background).async {
                self.captureSession.startRunning()
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if (captureSession?.isRunning == true) {
            captureSession.stopRunning()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if previewLayer != nil {
            previewLayer.frame = view.layer.bounds
        }
    }
}
