//
//  CartView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var cartManager: CartManager
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToCheckout = false
    @State private var showClearAlert     = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {

                    // ── Nav Bar ──────────────────────────────────────────
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color.appNavy)
                                .padding(10)
                                .background(Color.appLightBlue)
                                .clipShape(Circle())
                        }
                        .opacity(0) // Tab root — back hidden

                        Spacer()
                        Text("My Order")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Color.appNavy)
                        Spacer()

                        Button { showClearAlert = true } label: {
                            Image(systemName: "trash")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.red)
                                .padding(10)
                                .background(Color.red.opacity(0.1))
                                .clipShape(Circle())
                        }
                        .disabled(cartManager.cartItems.isEmpty)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 16)

                    if cartManager.cartItems.isEmpty {
                        EmptyCartView()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 12) {
                                ForEach(cartManager.cartItems) { item in
                                    CartItemRow(item: item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 4)
                            .padding(.bottom, 160) // space for sticky footer
                        }
                    }
                }
                .background(Color.appBackground)

                // ── Sticky Footer ────────────────────────────────────────
                if !cartManager.cartItems.isEmpty {
                    VStack(spacing: 0) {
                        // Dashed divider
                        Rectangle()
                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                            .foregroundStyle(Color.appBorder)
                            .frame(height: 1)
                            .padding(.horizontal, 20)

                        VStack(spacing: 14) {
                            HStack {
                                Text("Delivery Services:")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.appSecondary)
                                Spacer()
                                Text(cartManager.deliveryFee == 0
                                     ? "$0.00"
                                     : String(format: "$%.2f", cartManager.deliveryFee))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.appNavy)
                            }

                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Total price")
                                        .font(.caption)
                                        .foregroundStyle(Color.appSecondary)
                                    Text(String(format: "$%.2f", cartManager.total))
                                        .font(.title2.weight(.bold))
                                        .foregroundStyle(Color.appNavy)
                                }
                                Spacer()
                                NavigationLink(destination: CheckoutView()) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "figure.run")
                                            .foregroundStyle(Color.appOrange)
                                        Text("Checkout")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(.white)
                                    }
                                    .padding(.horizontal, 28)
                                    .padding(.vertical, 15)
                                    .background(Color.appNavy)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.white)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Clear Cart", isPresented: $showClearAlert) {
            Button("Clear", role: .destructive) { cartManager.clearCart() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Remove all items from your cart?")
        }
    }
}

// MARK: - Cart Item Row
struct CartItemRow: View {
    @EnvironmentObject var cartManager: CartManager
    let item: CartItem

    var body: some View {
        HStack(spacing: 14) {
            // Food image
            FoodImage(imageName: item.pizza.imageName)
                .frame(width: 80, height: 80)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(item.pizza.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.appNavy)
                Text(item.pizza.description)
                    .font(.caption)
                    .foregroundStyle(Color.appSecondary)
                Text(String(format: "$%.2f", item.totalPrice))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.appNavy)
                    .padding(.top, 2)
            }

            Spacer()

            // Stepper
            QuantityStepper(quantity: item.quantity) {
                cartManager.decrement(item)
            } onIncrement: {
                cartManager.increment(item)
            }
        }
        .padding(14)
        .cardStyle()
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                cartManager.remove(item)
            } label: {
                Label("Remove", systemImage: "trash")
            }
        }
    }
}

// MARK: - Empty Cart
private struct EmptyCartView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "cart")
                .font(.system(size: 64))
                .foregroundStyle(Color.appSecondary.opacity(0.5))
            Text("Your cart is empty")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.appNavy)
            Text("Add some delicious items\nto get started!")
                .font(.subheadline)
                .foregroundStyle(Color.appSecondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
