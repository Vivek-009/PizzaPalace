//
//  PizzaPalaceApp.swift
//  PizzaPalace
//
//  Vivek Limbani
//


import SwiftUI

@main
struct PizzaPalaceApp: App {
    @StateObject private var cartManager = CartManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cartManager)
        }
    }
}
