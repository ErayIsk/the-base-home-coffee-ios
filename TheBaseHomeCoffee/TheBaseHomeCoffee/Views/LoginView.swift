import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel
    
    var onNavigateToRegister: () -> Void
    var onLoginSuccess: () -> Void
    var onNavigateToMenu: () -> Void
    
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Soft glowing coffee-toned radial light in the background
            RadialGradient(
                colors: [Color(hex: "3A2216").opacity(0.4), .clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 40)
                    
                    // Logo and Title Area
                    VStack(spacing: 12) {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(Theme.goldGradient)
                            .padding(.bottom, 8)
                        
                        Text("The Base Home Coffee")
                            .font(.system(size: 32, weight: .bold, design: .serif))
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("COFFEE")
                            .font(.system(size: 16, weight: .semibold))
                            .tracking(8)
                            .foregroundColor(Theme.primaryGold)
                    }
                    .padding(.bottom, 20)
                    
                    // Form Container (Frosted Glassmorphism Card)
                    VStack(spacing: 20) {
                        Text("Giriş Yap")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Email Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("E-posta Adresi")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                            
                            HStack {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(Theme.primaryGold)
                                TextField("", text: $email)
                                    .foregroundColor(Theme.textPrimary)
                                    .emailKeyboard()
                                    .disableAutocapitalize()
                                    .disableAutocorrection(true)
                            }
                            .padding()
                            .background(Color.black.opacity(0.4))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Theme.borderGold, lineWidth: 1)
                            )
                        }
                        
                        // Password Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Şifre")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                            
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(Theme.primaryGold)
                                SecureField("", text: $password)
                                    .foregroundColor(Theme.textPrimary)
                                    .disableAutocapitalize()
                                    .disableAutocorrection(true)
                            }
                            .padding()
                            .background(Color.black.opacity(0.4))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Theme.borderGold, lineWidth: 1)
                            )
                        }
                        
                        // Error Field
                        if case .error(let message) = viewModel.uiState {
                            Text(message)
                                .font(.footnote)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 4)
                        }
                        
                        // Submit Button
                        if case .loading = viewModel.uiState {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                                .scaleEffect(1.2)
                                .padding(.vertical, 12)
                        } else {
                            Button(action: {
                                viewModel.login(email: email, password: password)
                            }) {
                                Text("GİRİŞ YAP")
                                    .font(.headline)
                                    .bold()
                                    .foregroundColor(Theme.darkBackground)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Theme.goldGradient)
                                    .cornerRadius(12)
                                    .shadow(color: Theme.primaryGold.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .frostedGlassCard()
                    .padding(.horizontal, 24)
                    
                    // Switch to Register View
                    Button(action: onNavigateToRegister) {
                        Text("Henüz hesabınız yok mu? **Kayıt Olun**")
                            .font(.footnote)
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding(.top, 8)
                    
                    // Guest access to menu
                    Button(action: onNavigateToMenu) {
                        HStack(spacing: 8) {
                            Image(systemName: "book.pages.fill")
                            Text("Kayıt Olmadan Menüyü İncele")
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .foregroundColor(Theme.primaryGold)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(Theme.cardBackground.opacity(0.6))
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Theme.borderGold, lineWidth: 1)
                        )
                    }
                    .padding(.top, 12)
                    
                    Spacer()
                }
            }
        }
        .onAppear {
            viewModel.resetState()
        }
        .onChange(of: viewModel.uiState) { state in
            if case .success = state {
                onLoginSuccess()
            }
        }
    }
}

#Preview {
    LoginView(viewModel: AuthViewModel(), onNavigateToRegister: {}, onLoginSuccess: {}, onNavigateToMenu: {})
}
