import SwiftUI
import PhotosUI
import FirebaseStorage

struct AdminAddProductView: View {
    var onBack: () -> Void
    
    @State private var selectedTab = 0 // 0: Yeni Ürün Ekle, 1: Ürünleri Yönet
    
    // Add Product Tab States
    @State private var name = ""
    @State private var selectedCategory = "Sıcak Kahveler"
    @State private var priceString = ""
    @State private var description = ""
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var selectedImage: UIImage? = nil
    
    @State private var isSubmitting = false
    @State private var errorMessage = ""
    @State private var showSuccess = false
    
    // Manage Products Tab States
    @State private var products: [Product] = []
    @State private var isLoadingProducts = false
    @State private var productsErrorMessage = ""
    @State private var editingProduct: Product? = nil
    
    let categories = [
        "Sıcak Kahveler", 
        "Soğuk Kahveler", 
        "Demleme Kahveler", 
        "Sıcak Sütlü Kahveler", 
        "Soğuk Sütlü Kahveler", 
        "Milkshake", 
        "Çaylar", 
        "Soğuk İçecekler", 
        "Sıcak Çikolatalar"
    ]
    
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
                    
                    Text("Menü & Ürün Yönetimi")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.darkBackground)
                
                // Tab Picker (Yeni Ürün Ekle vs Ürünleri Yönet)
                HStack(spacing: 0) {
                    Button(action: { selectedTab = 0 }) {
                        VStack(spacing: 8) {
                            Text("Yeni Ürün Ekle")
                                .fontWeight(.bold)
                                .foregroundColor(selectedTab == 0 ? Theme.primaryGold : Theme.textSecondary)
                            
                            Rectangle()
                                .fill(selectedTab == 0 ? Theme.primaryGold : Color.clear)
                                .frame(height: 2)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    Button(action: { 
                        selectedTab = 1
                        fetchProducts()
                    }) {
                        VStack(spacing: 8) {
                            Text("Ürünleri Yönet (\(products.count))")
                                .fontWeight(.bold)
                                .foregroundColor(selectedTab == 1 ? Theme.primaryGold : Theme.textSecondary)
                            
                            Rectangle()
                                .fill(selectedTab == 1 ? Theme.primaryGold : Color.clear)
                                .frame(height: 2)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .background(Theme.darkBackground)
                .padding(.top, 4)
                
                if selectedTab == 0 {
                    // TAB 0: ADD PRODUCT FORM
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            // Product Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Ürün Adı")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                TextField("Örn: Flat White, Latte...", text: $name)
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // Category Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Kategori")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                Picker("Kategori Seç", selection: $selectedCategory) {
                                    ForEach(categories, id: \.self) { cat in
                                        Text(cat).tag(cat)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Theme.cardBackground.opacity(0.6))
                                .cornerRadius(12)
                                .foregroundColor(Theme.textPrimary)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // Price
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Fiyat (₺)")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                TextField("Örn: 95", text: $priceString)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // Description
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Ürün Açıklaması")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                TextEditor(text: $description)
                                    .frame(height: 100)
                                    .padding(12)
                                    .scrollContentBackground(.hidden)
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .foregroundColor(Theme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                            }
                            
                            // Gallery Photo Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Ürün Fotoğrafı")
                                    .font(.headline)
                                    .foregroundColor(Theme.textPrimary)
                                
                                HStack(spacing: 16) {
                                    PhotosPicker(selection: $selectedItem, matching: .images) {
                                        HStack {
                                            Image(systemName: "photo")
                                            Text(selectedImage != nil ? "Fotoğrafı Değiştir" : "Fotoğraf Seç")
                                        }
                                        .font(.subheadline)
                                        .foregroundColor(Theme.primaryGold)
                                        .padding(.vertical, 12)
                                        .padding(.horizontal, 16)
                                        .background(Theme.cardBackground.opacity(0.6))
                                        .cornerRadius(12)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                                    }
                                    
                                    if let selectedImage = selectedImage {
                                        ZStack(alignment: .topTrailing) {
                                            Image(uiImage: selectedImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 64, height: 64)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                                            
                                            Button(action: {
                                                self.selectedItem = nil
                                                self.selectedImageData = nil
                                                self.selectedImage = nil
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.red)
                                                    .background(Color.white.clipShape(Circle()))
                                            }
                                            .offset(x: 5, y: -5)
                                        }
                                    }
                                }
                            }
                            .onChange(of: selectedItem) { newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                        await MainActor.run {
                                            selectedImageData = data
                                            selectedImage = UIImage(data: data)
                                        }
                                    }
                                }
                            }
                            
                            if !errorMessage.isEmpty {
                                Text(errorMessage)
                                    .foregroundColor(.red)
                                    .font(.subheadline)
                                    .padding(.horizontal, 4)
                            }
                            
                            // Submit Button
                            Button(action: saveProduct) {
                                HStack {
                                    if isSubmitting {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.darkBackground))
                                            .padding(.trailing, 8)
                                    }
                                    Text(isSubmitting ? "Kaydediliyor..." : "Menüye Ekle")
                                        .fontWeight(.bold)
                                }
                                .font(.headline)
                                .foregroundColor(Theme.darkBackground)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Theme.goldGradient)
                                .cornerRadius(16)
                                .shadow(color: Theme.primaryGold.opacity(0.3), radius: 6, x: 0, y: 3)
                            }
                            .disabled(isSubmitting)
                            .padding(.top, 10)
                        }
                        .padding(20)
                    }
                } else {
                    // TAB 1: MANAGE PRODUCTS LIST
                    if isLoadingProducts && products.isEmpty {
                        VStack {
                            Spacer()
                            ProgressView("Ürünler Yükleniyor...")
                                .tint(Theme.primaryGold)
                                .foregroundColor(Theme.textSecondary)
                            Spacer()
                        }
                    } else if !productsErrorMessage.isEmpty {
                        VStack {
                            Spacer()
                            Text(productsErrorMessage)
                                .foregroundColor(.red)
                            Button("Tekrar Dene") {
                                fetchProducts()
                            }
                            .padding()
                            .foregroundColor(Theme.primaryGold)
                            Spacer()
                        }
                    } else if products.isEmpty {
                        VStack {
                            Spacer()
                            Text("Menüde ürün bulunmuyor.")
                                .foregroundColor(Theme.textSecondary)
                            Spacer()
                        }
                    } else {
                        List {
                            ForEach(products) { product in
                                HStack(spacing: 12) {
                                    if !product.imageUrl.isEmpty {
                                        AsyncImage(url: URL(string: product.imageUrl)) { image in
                                            image.resizable()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .scaledToFill()
                                        .frame(width: 64, height: 64)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                                    } else {
                                        // Legacy fallback or placeholder
                                        let imageRes = product.id.hashValue % 2 == 0 ? "menu_img_1" : "menu_img_2"
                                        Image(imageRes)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 64, height: 64)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(product.name)
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text(product.category)
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                        Text(String(format: "%.2f ₺", product.price))
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(Theme.primaryGold)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(spacing: 8) {
                                        Button(action: { editingProduct = product }) {
                                            Text("Düzenle")
                                                .font(.caption)
                                                .bold()
                                                .foregroundColor(Theme.darkBackground)
                                                .padding(.vertical, 6)
                                                .padding(.horizontal, 12)
                                                .background(Theme.goldGradient)
                                                .cornerRadius(8)
                                        }
                                        
                                        Button(action: { deleteProduct(productId: product.id) }) {
                                            Text("Sil")
                                                .font(.caption)
                                                .bold()
                                                .foregroundColor(.white)
                                                .padding(.vertical, 6)
                                                .padding(.horizontal, 12)
                                                .background(Color.red.opacity(0.8))
                                                .cornerRadius(8)
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                                .listRowBackground(Theme.cardBackground.opacity(0.4))
                                .listRowSeparatorTint(Theme.borderGold.opacity(0.3))
                            }
                        }
                        .listStyle(PlainListStyle())
                        .refreshable {
                            fetchProducts()
                        }
                    }
                }
            }
            
            // Success Modal
            if showSuccess {
                ZStack {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Text("☕")
                            .font(.system(size: 64))
                        
                        Text("Ürün Eklendi!")
                            .font(.title2)
                            .bold()
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Yeni eklediğiniz ürün artık menüde sergilenecektir.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        
                        Button(action: {
                            showSuccess = false
                            selectedTab = 1
                            fetchProducts()
                        }) {
                            Text("Tamam")
                                .fontWeight(.bold)
                                .foregroundColor(Theme.darkBackground)
                                .padding(.vertical, 12)
                                .frame(width: 160)
                                .background(Theme.goldGradient)
                                .cornerRadius(10)
                        }
                    }
                    .padding(32)
                    .background(Theme.cardBackground)
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.borderGold, lineWidth: 1.5))
                    .padding(24)
                }
            }
        }
        .sheet(item: $editingProduct) { product in
            EditProductSheet(product: product, onDismiss: {
                editingProduct = nil
            }, onSave: {
                editingProduct = nil
                fetchProducts()
            })
        }
        .onAppear {
            fetchProducts()
        }
    }
    
    private func fetchProducts() {
        isLoadingProducts = true
        productsErrorMessage = ""
        FirestoreService.shared.getActiveProducts { result in
            DispatchQueue.main.async {
                isLoadingProducts = false
                switch result {
                case .success(let fetched):
                    self.products = fetched
                case .failure(let error):
                    self.productsErrorMessage = "Ürünler yüklenirken hata oluştu: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func deleteProduct(productId: String) {
        FirestoreService.shared.deleteProduct(productId: productId) { error in
            DispatchQueue.main.async {
                if error == nil {
                    fetchProducts()
                }
            }
        }
    }
    
    private func saveProduct() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedName.isEmpty || trimmedDesc.isEmpty || priceString.isEmpty {
            errorMessage = "Lütfen gerekli tüm alanları doldurun."
            return
        }
        
        guard let price = Double(priceString) else {
            errorMessage = "Geçersiz fiyat girdiniz."
            return
        }
        
        isSubmitting = true
        errorMessage = ""
        
        let generatedProductId = UUID().uuidString
        
        if let imageData = selectedImageData {
            // Upload photo first
            FirestoreService.shared.uploadProductImage(productId: generatedProductId, imageData: imageData) { result in
                switch result {
                case .success(let downloadUrl):
                    saveProductDocument(productId: generatedProductId, name: trimmedName, description: trimmedDesc, price: price, imageUrl: downloadUrl)
                case .failure(let error):
                    DispatchQueue.main.async {
                        isSubmitting = false
                        errorMessage = "Resim yükleme hatası: \(error.localizedDescription)"
                    }
                }
            }
        } else {
            saveProductDocument(productId: generatedProductId, name: trimmedName, description: trimmedDesc, price: price, imageUrl: "")
        }
    }
    
    private func saveProductDocument(productId: String, name: String, description: String, price: Double, imageUrl: String) {
        let newProduct = Product(
            id: productId,
            name: name,
            description: description,
            price: price,
            imageUrl: imageUrl,
            category: selectedCategory
        )
        
        FirestoreService.shared.addProduct(product: newProduct) { error in
            DispatchQueue.main.async {
                isSubmitting = false
                if let error = error {
                    errorMessage = "Ürün eklenirken hata oluştu: \(error.localizedDescription)"
                } else {
                    // Reset form fields
                    self.name = ""
                    self.priceString = ""
                    self.description = ""
                    self.selectedItem = nil
                    self.selectedImageData = nil
                    self.selectedImage = nil
                    
                    withAnimation {
                        showSuccess = true
                    }
                }
            }
        }
    }
}

struct EditProductSheet: View {
    let product: Product
    var onDismiss: () -> Void
    var onSave: () -> Void
    
    @State private var name: String
    @State private var selectedCategory: String
    @State private var priceString: String
    @State private var description: String
    @State private var imageUrl: String
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var selectedImage: UIImage? = nil
    
    @State private var isSubmitting = false
    @State private var errorMessage = ""
    
    let categories = [
        "Sıcak Kahveler", 
        "Soğuk Kahveler", 
        "Demleme Kahveler", 
        "Sıcak Sütlü Kahveler", 
        "Soğuk Sütlü Kahveler", 
        "Milkshake", 
        "Çaylar", 
        "Soğuk İçecekler", 
        "Sıcak Çikolatalar"
    ]
    
    init(product: Product, onDismiss: @escaping () -> Void, onSave: @escaping () -> Void) {
        self.product = product
        self.onDismiss = onDismiss
        self.onSave = onSave
        _name = State(initialValue: product.name)
        _selectedCategory = State(initialValue: product.category)
        _priceString = State(initialValue: String(product.price))
        _description = State(initialValue: product.description)
        _imageUrl = State(initialValue: product.imageUrl)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.darkBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Product Name
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ürün Adı")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            TextField("Örn: Flat White, Latte...", text: $name)
                                .padding()
                                .background(Theme.cardBackground.opacity(0.6))
                                .cornerRadius(12)
                                .foregroundColor(Theme.textPrimary)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        
                        // Category Picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Kategori")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            Picker("Kategori Seç", selection: $selectedCategory) {
                                ForEach(categories, id: \.self) { cat in
                                    Text(cat).tag(cat)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.cardBackground.opacity(0.6))
                            .cornerRadius(12)
                            .foregroundColor(Theme.textPrimary)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        
                        // Price
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Fiyat (₺)")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            TextField("Örn: 95", text: $priceString)
                                .keyboardType(.decimalPad)
                                .padding()
                                .background(Theme.cardBackground.opacity(0.6))
                                .cornerRadius(12)
                                .foregroundColor(Theme.textPrimary)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        
                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ürün Açıklaması")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            TextEditor(text: $description)
                                .frame(height: 100)
                                .padding(12)
                                .scrollContentBackground(.hidden)
                                .background(Theme.cardBackground.opacity(0.6))
                                .cornerRadius(12)
                                .foregroundColor(Theme.textPrimary)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                        }
                        
                        // Photo Editor
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ürün Fotoğrafı")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            HStack(spacing: 16) {
                                PhotosPicker(selection: $selectedItem, matching: .images) {
                                    HStack {
                                        Image(systemName: "photo")
                                        Text("Fotoğrafı Değiştir")
                                    }
                                    .font(.subheadline)
                                    .foregroundColor(Theme.primaryGold)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 16)
                                    .background(Theme.cardBackground.opacity(0.6))
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.borderGold, lineWidth: 1))
                                }
                                
                                if let selectedImage = selectedImage {
                                    Image(uiImage: selectedImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 64, height: 64)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                                } else if !imageUrl.isEmpty {
                                    AsyncImage(url: URL(string: imageUrl)) { img in
                                        img.resizable()
                                    } placeholder: {
                                        ProgressView()
                                    }
                                    .scaledToFill()
                                    .frame(width: 64, height: 64)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderGold, lineWidth: 1))
                                }
                            }
                        }
                        .onChange(of: selectedItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    await MainActor.run {
                                        selectedImageData = data
                                        selectedImage = UIImage(data: data)
                                    }
                                }
                            }
                        }
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.subheadline)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Ürünü Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal", action: onDismiss)
                        .foregroundColor(Theme.primaryGold)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        saveProduct()
                    } label: {
                        HStack {
                            if isSubmitting {
                                ProgressView()
                                    .tint(Theme.darkBackground)
                                    .padding(.trailing, 4)
                            }
                            Text("Kaydet")
                        }
                    }
                    .foregroundColor(Theme.primaryGold)
                    .disabled(isSubmitting)
                }
            }
        }
    }
    
    private func saveProduct() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedName.isEmpty || trimmedDesc.isEmpty || priceString.isEmpty {
            errorMessage = "Lütfen gerekli tüm alanları doldurun."
            return
        }
        
        guard let price = Double(priceString) else {
            errorMessage = "Geçersiz fiyat girdiniz."
            return
        }
        
        isSubmitting = true
        errorMessage = ""
        
        if let imageData = selectedImageData {
            // Upload new image
            FirestoreService.shared.uploadProductImage(productId: product.id, imageData: imageData) { result in
                switch result {
                case .success(let downloadUrl):
                    updateProductDocument(name: trimmedName, description: trimmedDesc, price: price, imageUrl: downloadUrl)
                case .failure(let error):
                    DispatchQueue.main.async {
                        isSubmitting = false
                        errorMessage = "Resim yükleme hatası: \(error.localizedDescription)"
                    }
                }
            }
        } else {
            updateProductDocument(name: trimmedName, description: trimmedDesc, price: price, imageUrl: imageUrl)
        }
    }
    
    private func updateProductDocument(name: String, description: String, price: Double, imageUrl: String) {
        let updated = Product(
            id: product.id,
            name: name,
            description: description,
            price: price,
            imageUrl: imageUrl,
            category: selectedCategory
        )
        
        FirestoreService.shared.updateProduct(product: updated) { error in
            DispatchQueue.main.async {
                isSubmitting = false
                if let error = error {
                    errorMessage = "Ürün güncellenirken hata oluştu: \(error.localizedDescription)"
                } else {
                    onSave()
                }
            }
        }
    }
}
