import Foundation
import Combine
import FirebaseFirestore

enum MenuState {
    case loading
    case success([Product])
    case error(String)
}

class MenuViewModel: ObservableObject {
    @Published var uiState: MenuState = .loading
    @Published var selectedCategory: String = "Hepsi"
    
    private let db = Firestore.firestore()
    private var snapshotListener: ListenerRegistration?
    
    init() {
        seedDatabaseWithRealMenu()
        loadProductsRealtime()
    }
    
    private func seedDatabaseWithRealMenu() {
        db.collection("products").getDocuments { [weak self] snapshot, error in
            guard let self = self, let snapshot = snapshot else { return }
            
            // If the database is empty or has fewer than 3 items, seed the default 18 products
            if snapshot.documents.count <= 2 {
                let seedProducts = [
                    Product(id: "m1", name: "Espresso", description: "Klasik İtalyan Espresso", price: 129.0, imageUrl: "", category: "Sıcak Kahveler"),
                    Product(id: "m2", name: "Double Espresso", description: "Çift Shot Espresso", price: 139.0, imageUrl: "", category: "Sıcak Kahveler"),
                    Product(id: "m3", name: "Americano", description: "Sıcak Su ile İnceltilmiş Espresso", price: 170.0, imageUrl: "", category: "Sıcak Kahveler"),
                    Product(id: "m4", name: "Türk Kahvesi", description: "Geleneksel Türk Kahvesi", price: 139.0, imageUrl: "", category: "Sıcak Kahveler"),
                    Product(id: "m5", name: "Filtre Kahve", description: "Taze Demlenmiş Filtre Kahve", price: 150.0, imageUrl: "", category: "Demleme Kahveler"),
                    Product(id: "m6", name: "V60 / Chemex / Kenya", description: "3. Nesil Demleme Kahveleri", price: 190.0, imageUrl: "", category: "Demleme Kahveler"),
                    Product(id: "m7", name: "Iced Americano", description: "Buzlu Americano", price: 170.0, imageUrl: "", category: "Soğuk Kahveler"),
                    Product(id: "m8", name: "Cold Brew", description: "Soğuk Demleme Kahve", price: 180.0, imageUrl: "", category: "Soğuk Kahveler"),
                    Product(id: "m9", name: "Caramel Macchiato", description: "Karamel Şuruplu Sütlü Kahve", price: 189.0, imageUrl: "", category: "Sıcak Sütlü Kahveler"),
                    Product(id: "m10", name: "Toffee Nut Latte", description: "Fındık Aromalı Sütlü Kahve", price: 199.0, imageUrl: "", category: "Sıcak Sütlü Kahveler"),
                    Product(id: "m11", name: "Iced Latte", description: "Buzlu Sütlü Kahve", price: 179.0, imageUrl: "", category: "Soğuk Sütlü Kahveler"),
                    Product(id: "m12", name: "Strawberry Shake", description: "Çilekli Milkshake", price: 240.0, imageUrl: "", category: "Milkshake"),
                    Product(id: "m13", name: "Oreo Shake", description: "Oreo Parçacıklı Milkshake", price: 260.0, imageUrl: "", category: "Milkshake"),
                    Product(id: "m14", name: "Çay (Black Tea)", description: "Klasik Türk Çayı", price: 60.0, imageUrl: "", category: "Çaylar"),
                    Product(id: "m15", name: "Chai Tea Latte", description: "Baharatlı Sütlü Çay", price: 159.0, imageUrl: "", category: "Çaylar"),
                    Product(id: "m16", name: "Cool Lime", description: "Naneli ve Limonlu Ferahlık", price: 189.0, imageUrl: "", category: "Soğuk İçecekler"),
                    Product(id: "m17", name: "Berry Mix Frozen", description: "Orman Meyveli Buzlu İçecek", price: 199.0, imageUrl: "", category: "Soğuk İçecekler"),
                    Product(id: "m18", name: "Sıcak / Bitter Çikolata", description: "Eritilmiş Sıcak Çikolata Serisi", price: 189.0, imageUrl: "", category: "Sıcak Çikolatalar")
                ]
                
                for product in seedProducts {
                    let map: [String: Any] = [
                        "productId": product.id,
                        "name": product.name,
                        "desc": product.description,
                        "price": product.price,
                        "category": product.category,
                        "img": product.imageUrl,
                        "isActive": true
                    ]
                    self.db.collection("products").document(product.id).setData(map)
                }
            }
        }
    }
    
    private func loadProductsRealtime() {
        snapshotListener = db.collection("products")
            .whereField("isActive", isEqualTo: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    DispatchQueue.main.async {
                        self.uiState = .error("Kahveleri çekerken hata: \(error.localizedDescription)")
                    }
                    return
                }
                
                guard let snapshot = snapshot else {
                    DispatchQueue.main.async {
                        self.uiState = .success([])
                    }
                    return
                }
                
                let productList = snapshot.documents.compactMap { doc -> Product? in
                    let data = doc.data()
                    let id = data["productId"] as? String ?? doc.documentID
                    let name = data["name"] as? String ?? ""
                    let description = data["desc"] as? String ?? ""
                    let price = data["price"] as? Double ?? 0.0
                    let imageUrl = data["img"] as? String ?? ""
                    let category = data["category"] as? String ?? "Genel"
                    
                    return Product(id: id, name: name, description: description, price: price, imageUrl: imageUrl, category: category)
                }
                
                DispatchQueue.main.async {
                    self.uiState = .success(productList)
                }
            }
    }
    
    deinit {
        snapshotListener?.remove()
    }
}
