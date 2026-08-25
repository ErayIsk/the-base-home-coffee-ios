import SwiftUI
import FirebaseAuth
import FirebaseRemoteConfig

enum AppScreen {
    case login
    case register
    case home
    case menu
    case cart
    case checkout
    case wallet
    case feedback
    case wheel
    case qrScanner
    case announcements
    case mysteryBox
    case profile
    case userRewards
    
    // Admin Subviews
    case adminDashboard
    case adminAddProduct
    case adminUserManagement
    case adminFeedback
    case adminNotification
    case adminCampaigns
    case adminQrRedemption
    case adminRewardsList
    case notificationHistory
}

struct ContentView: View {
    @State private var currentScreen: AppScreen = .login
    @State private var forceUpdateRequired = false
    @State private var storeUrl = ""
    
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject private var menuViewModel = MenuViewModel()
    
    var body: some View {
        ZStack {
            if forceUpdateRequired {
                ForceUpdateView(storeUrl: storeUrl)
            } else {
                switch currentScreen {
            case .login:
                LoginView(
                    viewModel: authViewModel,
                    onNavigateToRegister: {
                        currentScreen = .register
                    },
                    onLoginSuccess: {
                        currentScreen = .home
                    },
                    onNavigateToMenu: {
                        currentScreen = .menu
                    }
                )
            case .register:
                RegisterView(
                    viewModel: authViewModel,
                    onNavigateToLogin: {
                        currentScreen = .login
                    },
                    onRegisterSuccess: {
                        currentScreen = .home
                    }
                )
            case .home:
                HomeView(
                    viewModel: homeViewModel,
                    onNavigateToProfile: {
                        currentScreen = .profile
                    },
                    onNavigateToMenu: {
                        currentScreen = .menu
                    },
                    onNavigateToWheel: {
                        currentScreen = .wheel
                    },
                    onNavigateToWallet: {
                        currentScreen = .wallet
                    },
                    onNavigateToFeedback: {
                        currentScreen = .feedback
                    },
                    onNavigateToAdmin: {
                        currentScreen = .adminDashboard
                    },
                    onNavigateToQrScanner: {
                        currentScreen = .qrScanner
                    },
                    onNavigateToAnnouncements: {
                        currentScreen = .announcements
                    },
                    onNavigateToMysteryBox: {
                        currentScreen = .mysteryBox
                    },
                    onNavigateToUserRewards: {
                        currentScreen = .userRewards
                    },
                    onNavigateToNotifications: {
                        currentScreen = .notificationHistory
                    }
                )
            case .profile:
                ProfileView(
                    viewModel: homeViewModel,
                    onBack: {
                        currentScreen = .home
                    },
                    onLogoutSuccess: {
                        currentScreen = .login
                    }
                )

            case .menu:
                MenuView(
                    viewModel: menuViewModel,
                    isGuest: Auth.auth().currentUser == nil,
                    onBackToHome: {
                        if Auth.auth().currentUser != nil {
                            currentScreen = .home
                        } else {
                            currentScreen = .login
                        }
                    },
                    onNavigateToCart: {
                        currentScreen = .cart
                    }
                )
            case .cart:
                CartView(
                    onBack: {
                        currentScreen = .menu
                    },
                    onNavigateToCheckout: {
                        currentScreen = .checkout
                    }
                )
            case .checkout:
                CheckoutView(
                    userData: homeViewModel.userData,
                    onBack: {
                        currentScreen = .cart
                    },
                    onOrderPlaced: {
                        currentScreen = .home
                    }
                )
            case .wallet:
                WalletView(
                    userData: homeViewModel.userData,
                    onBack: {
                        currentScreen = .home
                    }
                )
            case .feedback:
                FeedbackView(
                    userData: homeViewModel.userData,
                    onBack: {
                        currentScreen = .home
                    }
                )
            case .wheel:
                WheelOfFortuneView(
                    viewModel: homeViewModel,
                    onBack: {
                        currentScreen = .home
                    }
                )
            case .announcements:
                AnnouncementsView(
                    viewModel: homeViewModel,
                    onBack: {
                        currentScreen = .home
                    }
                )
            case .qrScanner:
                QrScannerView(
                    onBack: {
                        currentScreen = .home
                    }
                )
            case .adminDashboard:
                AdminDashboardView(
                    onBack: {
                        currentScreen = .home
                    },
                    onNavigateToAddProduct: {
                        currentScreen = .adminAddProduct
                    },
                    onNavigateToUserManagement: {
                        currentScreen = .adminUserManagement
                    },
                    onNavigateToFeedbacks: {
                        currentScreen = .adminFeedback
                    },
                    onNavigateToNotification: {
                        currentScreen = .adminNotification
                    },
                    onNavigateToCampaigns: {
                        currentScreen = .adminCampaigns
                    },
                    onNavigateToQrRedemption: {
                        currentScreen = .adminQrRedemption
                    },
                    onNavigateToRewardsList: {
                        currentScreen = .adminRewardsList
                    }
                )
            case .adminAddProduct:
                AdminAddProductView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .adminUserManagement:
                AdminUserManagementView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .adminFeedback:
                AdminFeedbackView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .adminNotification:
                AdminNotificationView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .mysteryBox:
                MysteryBoxView(
                    viewModel: homeViewModel,
                    onBackToHome: {
                        currentScreen = .home
                    }
                )
            case .adminCampaigns:
                AdminCampaignsView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .userRewards:
                UserRewardsView(
                    viewModel: homeViewModel,
                    onBack: {
                        currentScreen = .home
                    }
                )
            case .adminQrRedemption:
                AdminQrRedemptionView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .adminRewardsList:
                AdminRewardsListView(
                    onBack: {
                        currentScreen = .adminDashboard
                    }
                )
            case .notificationHistory:
                NotificationHistoryView(
                    viewModel: homeViewModel,
                    onBack: {
                        currentScreen = .home
                    }
                )
                }
            }
        }
        .onAppear {
            checkAppVersion()
            checkActiveSession()
        }
        .onReceive(PushNotificationManager.shared.$pendingScreenToNavigate) { pendingScreen in
            if let screen = pendingScreen {
                withAnimation {
                    self.currentScreen = screen
                }
                PushNotificationManager.shared.clearPendingNavigation()
            }
        }
    }
    
    private func checkAppVersion() {
        let remoteConfig = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0 // Debug update speed
        remoteConfig.configSettings = settings
        
        let defaults: [String: NSObject] = [
            "min_supported_version_ios": "1.0.0" as NSObject,
            "ios_store_url": "https://apps.apple.com" as NSObject
        ]
        remoteConfig.setDefaults(defaults)
        
        remoteConfig.fetchAndActivate { status, error in
            DispatchQueue.main.async {
                let minVersion = remoteConfig.configValue(forKey: "min_supported_version_ios").stringValue ?? "1.0.0"
                self.storeUrl = remoteConfig.configValue(forKey: "ios_store_url").stringValue ?? "https://apps.apple.com"
                
                let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
                
                if self.isVersionLessThan(current: currentVersion, minRequired: minVersion) {
                    self.forceUpdateRequired = true
                }
            }
        }
    }
    
    private func isVersionLessThan(current: String, minRequired: String) -> Bool {
        let currentComponents = current.split(separator: ".").compactMap { Int($0) }
        let minComponents = minRequired.split(separator: ".").compactMap { Int($0) }
        
        let maxLength = max(currentComponents.count, minComponents.count)
        for i in 0..<maxLength {
            let currentPart = i < currentComponents.count ? currentComponents[i] : 0
            let minPart = i < minComponents.count ? minComponents[i] : 0
            
            if currentPart < minPart {
                return true
            } else if currentPart > minPart {
                return false
            }
        }
        return false
    }
    
    private func checkActiveSession() {
        if let user = Auth.auth().currentUser {
            if user.isEmailVerified {
                currentScreen = .home
            } else {
                AuthService.shared.logout()
                currentScreen = .login
            }
        } else {
            currentScreen = .login
        }
    }
}

#Preview {
    ContentView()
}
