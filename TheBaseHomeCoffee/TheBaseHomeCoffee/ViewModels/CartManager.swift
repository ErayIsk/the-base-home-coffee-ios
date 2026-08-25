import Foundation
import Combine

class CartManager: ObservableObject {
    static let shared = CartManager()
    
    @Published var cartItems: [CartItem] = []
    
    private init() {}
    
    func addProduct(product: Product, quantity: Int = 1) {
        if let index = cartItems.firstIndex(where: { $0.product.id == product.id }) {
            cartItems[index].quantity += quantity
        } else {
            cartItems.append(CartItem(product: product, quantity: quantity))
        }
    }
    
    func removeProduct(productId: String) {
        cartItems.removeAll(where: { $0.product.id == productId })
    }
    
    func updateQuantity(productId: String, quantity: Int) {
        if quantity <= 0 {
            removeProduct(productId: productId)
            return
        }
        if let index = cartItems.firstIndex(where: { $0.product.id == productId }) {
            cartItems[index].quantity = quantity
        }
    }
    
    func clearCart() {
        cartItems = []
    }
    
    func getTotalAmount() -> Double {
        return cartItems.reduce(0.0) { $0 + $1.subtotal }
    }
    
    func getTotalItemsCount() -> Int {
        return cartItems.reduce(0) { $0 + $1.quantity }
    }
}
