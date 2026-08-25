import SwiftUI

struct RegisterView: View {
    @ObservedObject var viewModel: AuthViewModel
    
    var onNavigateToLogin: () -> Void
    var onRegisterSuccess: () -> Void
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            // Soft glowing coffee-toned radial light in the background
            RadialGradient(
                colors: [Color(hex: "3A2216").opacity(0.4), .clear],
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 40)
                    
                    // Logo and Title Area
                    VStack(spacing: 8) {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(Theme.goldGradient)
                            .padding(.bottom, 4)
                        
                        Text("Hemen Kayıt Ol")
                            .font(.system(size: 30, weight: .bold, design: .serif))
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Aileni Büyüt ☕")
                            .font(.system(size: 15))
                            .foregroundColor(Theme.primaryGold)
                    }
                    .padding(.bottom, 10)
                    
                    // Form Container (Frosted Glassmorphism Card)
                    VStack(spacing: 16) {
                        Text("Yeni Hesap")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Full Name Input
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ad Soyad")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                            
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(Theme.primaryGold)
                                TextField("", text: $fullName)
                                    .foregroundColor(Theme.textPrimary)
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
                        
                        // Email Input
                        VStack(alignment: .leading, spacing: 6) {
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
                        
                        let domains = ["gmail.com", "outlook.com", "hotmail.com", "icloud.com"]
                        let showSuggestions = email.contains("@") && !domains.contains { email.hasSuffix("@" + $0) }
                        
                        if showSuggestions {
                            let prefix = email.components(separatedBy: "@").first ?? ""
                            let typedDomain = email.components(separatedBy: "@").last ?? ""
                            let filteredDomains = domains.filter { $0.hasPrefix(typedDomain.lowercased()) }
                            
                            if !filteredDomains.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(filteredDomains, id: \.self) { domain in
                                            Button(action: {
                                                email = "\(prefix)@\(domain)"
                                            }) {
                                                Text(domain)
                                                    .font(.system(size: 11, weight: .bold))
                                                    .foregroundColor(Theme.primaryGold)
                                                    .padding(.horizontal, 10)
                                                    .padding(.vertical, 6)
                                                    .background(Theme.cardBackground)
                                                    .cornerRadius(8)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 8)
                                                            .stroke(Theme.borderGold.opacity(0.5), lineWidth: 1)
                                                    )
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        

                        
                        // Password Input
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Şifre (Min 6 Karakter)")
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
                        
                        // Password Confirm Input
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Şifre Tekrar")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                            
                            HStack {
                                Image(systemName: "lock.shield.fill")
                                    .foregroundColor(Theme.primaryGold)
                                SecureField("Şifrenizi tekrar girin...", text: $confirmPassword)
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
                                .padding(.top, 2)
                        }
                        
                        // Submit Button
                        if case .loading = viewModel.uiState {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                                .scaleEffect(1.2)
                                .padding(.vertical, 12)
                        } else {
                            Button(action: {
                                viewModel.register(email: email, password: password, confirmPassword: confirmPassword, fullName: fullName)
                            }) {
                                Text("KAYIT OL")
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
                    
                    // Switch to Login View
                    Button(action: onNavigateToLogin) {
                        Text("Zaten hesabınız var mı? **Giriş Yapın**")
                            .font(.footnote)
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                }
            }
            
        }
        .onAppear {
            viewModel.resetState()
        }
        .onChange(of: viewModel.uiState) { state in
            if case .success = state {
                onRegisterSuccess()
            }
        }
    }
}

#Preview {
    RegisterView(viewModel: AuthViewModel(), onNavigateToLogin: {}, onRegisterSuccess: {})
}
