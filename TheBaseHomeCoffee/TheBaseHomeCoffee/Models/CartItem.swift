import Foundation

struct CartItem: Identifiable, Hashable {
    var id: String { product.id }
    let product: Product
    var quantity: Int
    
    var subtotal: Double {
        product.price * Double(quantity)
    }
}
