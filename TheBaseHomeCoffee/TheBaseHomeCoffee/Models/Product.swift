import Foundation

struct Product: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let price: Double
    let imageUrl: String
    let category: String
    
    init(id: String, name: String, description: String, price: Double, imageUrl: String, category: String = "Genel") {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.imageUrl = imageUrl
        self.category = category
    }
}
