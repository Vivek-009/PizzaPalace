//
//  CartManager.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI
import Combine

class CartManager: ObservableObject {

    // MARK: - Published State
    @Published var cartItems: [CartItem] = []
    @Published var placedOrders: [PlacedOrder] = []
    @Published var selectedPaymentIndex: Int = 0
    @Published var deliveryCity: String   = "Warsaw/Poland"
    @Published var deliveryStreet: String = "Koszykowa 56A"

    let paymentCards: [PaymentCard] = AppData.paymentCards

    // MARK: - Computed
    var cartCount: Int   { cartItems.reduce(0) { $0 + $1.quantity } }
    var subtotal: Double { cartItems.reduce(0) { $0 + $1.totalPrice } }
    var deliveryFee: Double { subtotal > 20 ? 0.0 : 2.99 }
    var total: Double    { subtotal + deliveryFee }

    var formattedTotal: String { String(format: "$%.2f", total) }

    // MARK: - Cart Operations

    func addToCart(_ pizza: Pizza, size: PizzaSize = .medium, quantity: Int = 1) {
        if let idx = cartItems.firstIndex(where: { $0.pizza.id == pizza.id && $0.selectedSize == size }) {
            cartItems[idx].quantity += quantity
        } else {
            cartItems.append(CartItem(pizza: pizza, quantity: quantity, selectedSize: size))
        }
    }

    func increment(_ item: CartItem) {
        guard let idx = cartItems.firstIndex(where: { $0.id == item.id }) else { return }
        cartItems[idx].quantity += 1
    }

    func decrement(_ item: CartItem) {
        guard let idx = cartItems.firstIndex(where: { $0.id == item.id }) else { return }
        if cartItems[idx].quantity <= 1 {
            cartItems.remove(at: idx)
        } else {
            cartItems[idx].quantity -= 1
        }
    }

    func remove(_ item: CartItem) {
        cartItems.removeAll { $0.id == item.id }
    }

    func clearCart() { cartItems = [] }

    // MARK: - Order Placement

    @discardableResult
    func placeOrder() -> PlacedOrder {
        let order = PlacedOrder(
            items: cartItems,
            total: total,
            date: Date(),
            status: .placed,
            deliveryAddress: "\(deliveryCity), \(deliveryStreet)",
            estimatedMinutes: Int.random(in: 25...35)
        )
        placedOrders.insert(order, at: 0)
        clearCart()
        return order
    }

    // MARK: - Favorite toggle (pizza-level)
    func toggleFavorite(_ pizza: Pizza) -> Pizza {
        var updated = pizza
        updated.isFavorite.toggle()
        return updated
    }
}
