//
//  Models.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import Foundation

// MARK: - Enums

enum PizzaCategory: String, CaseIterable, Identifiable {
    case pizza  = "Pizza"
    case burger = "Burgers"
    case drinks = "Cold Drinks"
    var id: String { rawValue }
    var sfSymbol: String {
        switch self {
        case .pizza:  return "circle.grid.2x2.fill"
        case .burger: return "square.on.square.fill"
        case .drinks: return "cup.and.saucer.fill"
        }
    }
}

enum PizzaSize: String, CaseIterable, Identifiable {
    case small  = "Small"
    case medium = "Medium"
    case large  = "Large"
    var id: String { rawValue }
    var priceMultiplier: Double {
        switch self { case .small: return 0.75; case .medium: return 1.0; case .large: return 1.35 }
    }
    var weight: String {
        switch self { case .small: return "200 gr"; case .medium: return "300 gr"; case .large: return "450 gr" }
    }
}

enum OrderStatus: String, CaseIterable {
    case placed    = "Order Placed"
    case confirmed = "Confirmed"
    case preparing = "Preparing"
    case onTheWay  = "On the Way"
    case delivered = "Delivered"

    var sfSymbol: String {
        switch self {
        case .placed:    return "checkmark.circle.fill"
        case .confirmed: return "clock.fill"
        case .preparing: return "fork.knife.circle.fill"
        case .onTheWay:  return "bicycle.circle.fill"
        case .delivered: return "house.circle.fill"
        }
    }
    var stepIndex: Int { OrderStatus.allCases.firstIndex(of: self) ?? 0 }
}

// MARK: - Models

struct Ingredient: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let imageName: String
}

struct Pizza: Identifiable, Hashable {
    let id: UUID
    let name: String
    let description: String
    let imageName: String
    let basePrice: Double
    let category: PizzaCategory
    let ingredients: [Ingredient]
    var isFavorite: Bool = false
    var isPopular: Bool   = false
    var badge: String?    = nil

    func price(for size: PizzaSize) -> Double { basePrice * size.priceMultiplier }

    static func == (lhs: Pizza, rhs: Pizza) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct CartItem: Identifiable {
    let id = UUID()
    var pizza: Pizza
    var quantity: Int
    var selectedSize: PizzaSize

    var unitPrice: Double  { pizza.price(for: selectedSize) }
    var totalPrice: Double { unitPrice * Double(quantity) }
}

struct PaymentCard: Identifiable {
    let id = UUID()
    let name: String
    let maskedNumber: String
    let sfSymbol: String
}

struct PlacedOrder: Identifiable {
    let id = UUID()
    let items: [CartItem]
    let total: Double
    let date: Date
    var status: OrderStatus
    let deliveryAddress: String
    let estimatedMinutes: Int
}

// MARK: - Sample Data

enum AppData {
    static let ingredients: [Ingredient] = [
        Ingredient(name: "Onion",    imageName: "ing_onion"),
        Ingredient(name: "Mush",     imageName: "ing_mushroom"),
        Ingredient(name: "Banana",   imageName: "ing_banana"),
        Ingredient(name: "Oranges",  imageName: "ing_orange"),
        Ingredient(name: "Strawbe",  imageName: "ing_strawberry")
    ]

    static let pizzas: [Pizza] = [
        Pizza(id: UUID(), name: "Pepperoni Fresh",
              description: "With extra cheese and bell peppers",
              imageName: "pizza1", basePrice: 12.45,
              category: .pizza, ingredients: ingredients,
              isPopular: true, badge: "Popular Choice"),

        Pizza(id: UUID(), name: "Meaty Pizza",
              description: "Beef, Onion, Mushroom",
              imageName: "pizza2", basePrice: 7.50,
              category: .pizza, ingredients: ingredients),

        Pizza(id: UUID(), name: "Mexican Spice",
              description: "Jalapeño, Corn, Chili",
              imageName: "pizza3", basePrice: 6.45,
              category: .pizza, ingredients: ingredients),

        Pizza(id: UUID(), name: "BBQ Classic",
              description: "Smoky BBQ with caramelised onion",
              imageName: "pizza4", basePrice: 9.99,
              category: .pizza, ingredients: ingredients),

        Pizza(id: UUID(), name: "Smokehous Burger",
              description: "Juicy beef patty with lettuce",
              imageName: "Burger", basePrice: 13.45,
              category: .burger, ingredients: []),

        Pizza(id: UUID(), name: "Beef Hotdog",
              description: "Classic smoked beef hotdog",
              imageName: "Hotdog", basePrice: 13.45,
              category: .burger, ingredients: []),

        Pizza(id: UUID(), name: "Lemonade",
              description: "Fresh squeezed with mint",
              imageName: "Lemonade", basePrice: 3.99,
              category: .drinks, ingredients: []),
    ]

    static let paymentCards: [PaymentCard] = [
        PaymentCard(name: "Credit card",  maskedNumber: "4337**** ** 9902", sfSymbol: "creditcard.fill"),
        PaymentCard(name: "Debit card",   maskedNumber: "7634**** ** 9087", sfSymbol: "wallet.pass.fill"),
    ]
}
