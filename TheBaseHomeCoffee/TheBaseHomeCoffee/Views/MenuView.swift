import SwiftUI

struct MenuView: View {
    @ObservedObject var viewModel: MenuViewModel
    @ObservedObject var cartManager = CartManager.shared
    let isGuest: Bool
    
    var onBackToHome: () -> Void
    var onNavigateToCart: () -> Void
    
    let categories = ["Hepsi", "Sıcak Kahveler", "Soğuk Kahveler", "Demleme Kahveler", "Sıcak Sütlü Kahveler", "Soğuk Sütlü Kahveler", "Milkshake", "Çaylar", "Soğuk İçecekler", "Sıcak Çikolatalar"]
    
    var body: some View {
        ZStack {
            // Background
            Theme.darkBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header Bar
                HStack {
                    Button(action: onBackToHome) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .fontWeight(.bold)
                            Text("Geri")
                        }
                        .foregroundColor(Theme.primaryGold)
                    }
                    
                    Spacer()
                    
                    Text("Menü")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    // Cart Button with Badge
                    if !isGuest {
                        Button(action: onNavigateToCart) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: "cart.fill")
                                    .font(.title3)
                                    .foregroundColor(Theme.textPrimary)
                                    .padding(8)
                                
                                let count = cartManager.getTotalItemsCount()
                                if count > 0 {
                                    Text("\(count)")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(4)
                                        .background(Color.red)
                                        .clipShape(Circle())
                                        .offset(x: 5, y: -5)
                                }
                            }
                        }
                    } else {
                        Color.clear
                            .frame(width: 40, height: 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                // Horizontal Categories Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(categories, id: \.self) { cat in
                            Button(action: {
                                viewModel.selectedCategory = cat
                            }) {
                                Text(cat)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(viewModel.selectedCategory == cat ? Theme.primaryGold : Theme.cardBackground)
                                    .foregroundColor(viewModel.selectedCategory == cat ? Theme.darkBackground : Theme.textPrimary)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Theme.borderGold, lineWidth: viewModel.selectedCategory == cat ? 0 : 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
                
                // Products list
                BoxView {
                    switch viewModel.uiState {
                    case .loading:
                        VStack {
                            Spacer()
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                                .scaleEffect(1.5)
                            Spacer()
                        }
                    case .error(let message):
                        VStack {
                            Spacer()
                            Text("Bir hata oluştu:\n\(message)")
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding()
                            Spacer()
                        }
                    case .success(let products):
                        let filteredProducts = products.filter {
                            viewModel.selectedCategory == "Hepsi" || $0.category == viewModel.selectedCategory
                        }
                        
                        if filteredProducts.isEmpty {
                            VStack(spacing: 12) {
                                Spacer()
                                Image(systemName: "mug.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(Theme.textSecondary.opacity(0.5))
                                Text("Bu kategoride ürün bulunamadı.")
                                    .foregroundColor(Theme.textSecondary)
                                    .font(.subheadline)
                                Spacer()
                            }
                            .frame(maxWidth: .infinity)
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 16) {
                                    ForEach(filteredProducts) { product in
                                        ProductCardView(product: product, isGuest: isGuest) {
                                            cartManager.addProduct(product: product)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 8)
                            }
                        }
                    }
                }
            }
        }
    }
}

// SwiftUI Helper: Container view representing Box
struct BoxView<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ProductCardView: View {
    let product: Product
    let isGuest: Bool
    var onAddToCart: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Elegant Coffee Icon or Image
            ZStack {
                Theme.darkBackground
                    .frame(width: 80, height: 80)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                
                if !product.imageUrl.isEmpty && product.imageUrl.hasPrefix("http") {
                    AsyncImage(url: URL(string: product.imageUrl)) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Theme.primaryGold))
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        case .failure:
                            Image(systemName: getSystemIconForCategory(product.category))
                                .font(.title)
                                .foregroundStyle(Theme.goldGradient)
                        @unknown default:
                            Image(systemName: getSystemIconForCategory(product.category))
                                .font(.title)
                                .foregroundStyle(Theme.goldGradient)
                        }
                    }
                } else {
                    Image(systemName: getSystemIconForCategory(product.category))
                        .font(.title)
                        .foregroundStyle(Theme.goldGradient)
                }
            }
            .frame(width: 80, height: 80)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(product.name)
                    .font(.headline)
                    .bold()
                    .foregroundColor(Theme.textPrimary)
                
                Text(product.description)
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 10) {
                Text("₺\(Int(product.price))")
                    .font(.headline)
                    .fontWeight(.black)
                    .foregroundColor(Theme.secondaryGold)
                
                if !isGuest {
                    Button(action: onAddToCart) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Theme.darkBackground)
                            .padding(10)
                            .background(Theme.goldGradient)
                            .cornerRadius(8)
                            .shadow(color: Theme.primaryGold.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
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
    
    // Choose icon based on product category
    private func getSystemIconForCategory(_ cat: String) -> String {
        switch cat {
        case "Sıcak Kahveler", "Sıcak Sütlü Kahveler", "Demleme Kahveler":
            return "cup.and.saucer.fill"
        case "Soğuk Kahveler", "Soğuk Sütlü Kahveler", "Milkshake", "Soğuk İçecekler":
            return "mug.fill"
        case "Çaylar":
            return "leaf.fill"
        case "Sıcak Çikolatalar":
            return "heart.fill"
        default:
            return "cup.and.saucer.fill"
        }
    }
}

#Preview {
    MenuView(viewModel: MenuViewModel(), isGuest: false, onBackToHome: {}, onNavigateToCart: {})
}
