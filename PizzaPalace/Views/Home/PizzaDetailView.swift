//
//  PizzaDetailView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI

struct PizzaDetailView: View {
    @EnvironmentObject var cartManager: CartManager
    @Environment(\.dismiss) private var dismiss
    
    let pizza: Pizza
    
    var namespace: Namespace.ID? = nil
    @Binding var isPresented: Bool
    @Binding var selectedPizza: Pizza?
    
    @State private var quantity: Int = 1
    @State private var selectedSize: PizzaSize = .medium
    @State private var isFavorite: Bool = false
    @State private var addedToCart: Bool = false
    
    private var currentPrice: Double {
        pizza.price(for: selectedSize) * Double(quantity)
    }
    
    init(pizza: Pizza) {
        self.pizza = pizza
        self.namespace = nil
        self._isPresented = .constant(true)
        self._selectedPizza = .constant(nil)
    }
    
    init(
        pizza: Pizza,
        namespace: Namespace.ID,
        isPresented: Binding<Bool>,
        selectedPizza: Binding<Pizza?>
    ) {
        self.pizza = pizza
        self.namespace = namespace
        self._isPresented = isPresented
        self._selectedPizza = selectedPizza
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                VStack {
                    HStack {
                        Button { close() } label: {
                            Image(systemName: "chevron.left")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color.appNavy)
                                .padding(10)
                                .background(.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                        }
                        
                        Spacer()
                        
                        Text(pizza.name)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Color.appOrange)
                        
                        Spacer()
                        
                        Button { isFavorite.toggle() } label: {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(isFavorite ? .red : Color.appNavy)
                                .padding(10)
                                .background(.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                }
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        FoodImage(imageName: pizza.imageName, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                            .frame(height: 280)
                            .background(Color.appLightBlue)
                            .cornerRadius(12)
                            .padding(.top, 8)
                            .matchedGeometryEffect(
                                id: "\(pizza.id)-image",
                                in: namespace ?? Namespace().wrappedValue,
                                isSource: selectedPizza?.id == pizza.id && isPresented
                            )
                        
                        
                        VStack(spacing: 12) {
                            Text(pizza.description)
                                .font(.subheadline)
                                .foregroundStyle(Color.appSecondary)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                            
                            QuantityStepper(quantity: quantity) {
                                if quantity > 1 { quantity -= 1 }
                            } onIncrement: {
                                quantity += 1
                            }
                        }
                        
                        HStack(spacing: 10) {
                            InfoPill(label: "Size",   value: selectedSize.rawValue)
                            InfoPill(label: "Weight", value: selectedSize.weight)
                            InfoPill(label: "Price",
                                     value: String(format: "$%.2f", pizza.price(for: selectedSize)),
                                     valueColor: Color.appOrange)
                        }
                        
                        if !pizza.ingredients.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Ingredients")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(Color.appNavy)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 14) {
                                        ForEach(pizza.ingredients) { ing in
                                            IngredientChip(ingredient: ing)
                                        }
                                    }
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Select Size")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(Color.appNavy)
                            
                            HStack(spacing: 10) {
                                ForEach(PizzaSize.allCases) { size in
                                    SizeButton(size: size, isSelected: selectedSize == size) {
                                        withAnimation(.spring(response: 0.3)) { selectedSize = size }
                                    }
                                }
                            }
                        }
                        
                        Spacer(minLength: 90)
                    }
                    .padding(20)
                    .background(Color.appBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .offset(y: -24)
                }
            }
            .background(Color.appBackground)
            
            VStack(spacing: 0) {
                Divider()
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Total price")
                            .font(.caption)
                            .foregroundStyle(Color.appSecondary)
                        Text(String(format: "$%.2f", currentPrice))
                            .font(.title3.weight(.bold))
                            .foregroundStyle(Color.appNavy)
                    }
                    
                    Spacer()
                    
                    Button {
                        cartManager.addToCart(pizza, size: selectedSize, quantity: quantity)
                        withAnimation { addedToCart = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation { addedToCart = false }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: addedToCart ? "checkmark" : "cart.badge.plus")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color.appOrange)
                            Text(addedToCart ? "Added!" : "Add to Cart")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 28)
                        .padding(.vertical, 15)
                        .background(addedToCart ? Color.green : Color.appNavy)
                        .clipShape(Capsule())
                        .animation(.easeInOut(duration: 0.3), value: addedToCart)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(.white)
            }
        }
        .navigationBarHidden(true)
        .onAppear { isFavorite = pizza.isFavorite }
    }
    
    
    private func close() {
        if namespace != nil {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                isPresented = false
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                selectedPizza = nil
            }
        } else {
            dismiss()
        }
    }
}

// MARK: - Info Pill
private struct InfoPill: View {
    let label: String
    let value: String
    var valueColor: Color = Color.appNavy

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.appSecondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Ingredient Chip
private struct IngredientChip: View {
    let ingredient: Ingredient

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Color.appLightBlue
                FoodImage(imageName: ingredient.imageName, contentMode: .fit)
                    .padding(6)
            }
            .frame(width: 54, height: 54)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Text(ingredient.name)
                .font(.caption2)
                .foregroundStyle(Color.appNavy)
        }
    }
}

// MARK: - Size Button
private struct SizeButton: View {
    let size: PizzaSize
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(size.rawValue)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? .white : Color.appNavy)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isSelected ? Color.appNavy : Color.appCard)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: .black.opacity(isSelected ? 0 : 0.05), radius: 4, x: 0, y: 2)
        }
    }
}
