//
//  ContentView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {

            // MARK: Home
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
            }
            .tag(0)

            // MARK: Discovery
            NavigationStack {
                DiscoveryView()
            }
            .tabItem {
                Label("Discovery", systemImage: selectedTab == 1 ? "safari.fill" : "safari")
            }
            .tag(1)

            // MARK: Cart
            NavigationStack {
                CartView()
            }
            .tabItem {
                Label("Cart", systemImage: selectedTab == 2 ? "cart.fill" : "cart")
            }
            .badge(cartManager.cartCount > 0 ? "\(cartManager.cartCount)" : nil)
            .tag(2)

            // MARK: Orders
            NavigationStack {
                OrdersView()
            }
            .tabItem {
                Label("Orders", systemImage: selectedTab == 3 ? "shippingbox.fill" : "shippingbox")
            }
            .tag(3)
        }
        .tint(Color.appNavy)
        .onReceive(NotificationCenter.default.publisher(for: .switchToCart)) { _ in
            selectedTab = 2
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToOrders)) { _ in
            selectedTab = 3
        }
    }
}


