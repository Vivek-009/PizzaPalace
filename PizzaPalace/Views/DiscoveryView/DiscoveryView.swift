//
//  DiscoveryView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI

struct DiscoveryView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var searchText: String = ""
    @State private var selectedCategory: PizzaCategory? = nil
    @State private var sortByPrice: Bool = false

    private var displayed: [Pizza] {
        var list = AppData.pizzas
        if let cat = selectedCategory { list = list.filter { $0.category == cat } }
        if !searchText.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        if sortByPrice { list = list.sorted { $0.basePrice < $1.basePrice } }
        return list
    }

    var body: some View {
        VStack(spacing: 0) {

            VStack(spacing: 14) {
                HStack {
                    Text("Discover")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Color.appNavy)
                    Spacer()
                    Button {
                        withAnimation { sortByPrice.toggle() }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.arrow.down")
                                .font(.caption.weight(.semibold))
                            Text(sortByPrice ? "By Price" : "Sort")
                                .font(.caption.weight(.semibold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(sortByPrice ? Color.appNavy : Color.appLightBlue)
                        .foregroundStyle(sortByPrice ? .white : Color.appNavy)
                        .clipShape(Capsule())
                    }
                }

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color.appSecondary)
                    TextField("Search pizzas, burgers…", text: $searchText)
                        .font(.subheadline)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.appCard)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button {
                            withAnimation(.spring(response: 0.3)) { selectedCategory = nil }
                        } label: {
                            Text("All")
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 18).padding(.vertical, 9)
                                .background(selectedCategory == nil ? Color.appNavy : Color.appCard)
                                .foregroundStyle(selectedCategory == nil ? .white : Color.appNavy)
                                .clipShape(Capsule())
                                .shadow(color: .black.opacity(selectedCategory == nil ? 0 : 0.05), radius: 4)
                        }

                        ForEach(PizzaCategory.allCases) { cat in
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedCategory = (selectedCategory == cat) ? nil : cat
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: cat.sfSymbol).font(.caption)
                                    Text(cat.rawValue).font(.subheadline.weight(.medium))
                                }
                                .padding(.horizontal, 16).padding(.vertical, 9)
                                .background(selectedCategory == cat ? Color.appNavy : Color.appCard)
                                .foregroundStyle(selectedCategory == cat ? .white : Color.appNavy)
                                .clipShape(Capsule())
                                .shadow(color: .black.opacity(selectedCategory == cat ? 0 : 0.05), radius: 4)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 14)
            .background(Color.appBackground)

            if displayed.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundStyle(Color.appSecondary.opacity(0.4))
                    Text("No results found")
                        .font(.headline)
                        .foregroundStyle(Color.appNavy)
                    Text("Try a different search or category")
                        .font(.subheadline)
                        .foregroundStyle(Color.appSecondary)
                }
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(displayed) { pizza in
                            NavigationLink(destination: PizzaDetailView(pizza: pizza)) {
                                DiscoveryRow(pizza: pizza) {
                                    cartManager.addToCart(pizza, size: .medium)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .padding(.bottom, 20)
                }
            }
        }
        .background(Color.appBackground)
        .navigationBarHidden(true)
    }
}

// MARK: - Discovery Row
private struct DiscoveryRow: View {
    let pizza: Pizza
    let onAdd: () -> Void
    @State private var added = false

    var body: some View {
        HStack(spacing: 14) {
            FoodImage(imageName: pizza.imageName)
                .frame(width: 88, height: 88)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                if let badge = pizza.badge {
                    Text(badge)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.appOrange)
                }
                Text(pizza.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.appNavy)
                Text(pizza.description)
                    .font(.caption)
                    .foregroundStyle(Color.appSecondary)
                    .lineLimit(2)
                Text(String(format: "$%.2f", pizza.basePrice))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.appNavy)
                    .padding(.top, 2)
            }

            Spacer()

            Button {
                onAdd()
                added = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { added = false }
            } label: {
                Image(systemName: added ? "checkmark" : "plus")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(added ? Color.green : Color.appOrange)
                    .clipShape(Circle())
                    .animation(.spring(response: 0.3), value: added)
            }
        }
        .padding(14)
        .cardStyle()
    }
}
