//
//  HomeView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var selectedCategory: PizzaCategory = .pizza
    @State private var searchText: String = ""

    private var filteredItems: [Pizza] {
        let byCategory = AppData.pizzas.filter { $0.category == selectedCategory }
        guard !searchText.isEmpty else { return byCategory }
        return byCategory.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.description.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var featured: Pizza? { filteredItems.first { $0.isPopular } ?? filteredItems.first }
    private var grid: [Pizza]   { filteredItems.filter { !($0.isPopular) }.prefix(4).map { $0 } }
    
    @Namespace private var animation
    @State private var selectedPizza: Pizza?
    @State private var showDetail = false
    

    var body: some View {
        ZStack {
              mainContent

              if let pizza = selectedPizza, showDetail {
                  PizzaDetailView(
                      pizza: pizza,
                      namespace: animation,
                      isPresented: $showDetail,
                      selectedPizza: $selectedPizza
                  )
                  .zIndex(10)
              }
          }
        .background(Color.appBackground)
        .navigationBarHidden(true)
    }
    
    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 0) {

            HStack {
                Button { } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.title2.weight(.medium))
                        .foregroundStyle(Color.appNavy)
                }
                Spacer()
                Text("Slice & Savor")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.appNavy)
                Spacer()
                Button { } label: {
                    Image(systemName: "bell")
                        .font(.body)
                        .foregroundStyle(Color.appNavy)
                        .padding(9)
                        .background(Color.appLightBlue)
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 20)

            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {

                    headerSection

                    Section(header: stickyHeader) {
                        contentSection
                    }
                }
            }
        }
        .background(Color.appBackground)
        .navigationBarHidden(true)
    }
    
    
    private var stickyHeader: some View {
        VStack(spacing: 12) {

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.appSecondary)

                TextField("Search your fav food", text: $searchText)
                    .font(.subheadline)

                Spacer()

                Button { } label: {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundStyle(Color.appNavy)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PizzaCategory.allCases) { cat in
                        CategoryPill(
                            category: cat,
                            isSelected: selectedCategory == cat
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                selectedCategory = cat
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.appBackground)
    }
    
    
    private var contentSection: some View {
        VStack(spacing: 0) {

            HStack {
                Text("Top of the week")
                    .font(.headline).fontWeight(.bold)
                    .foregroundStyle(Color.appNavy)

                Spacer()

                Button("View All") { }
                    .font(.subheadline)
                    .foregroundStyle(Color.appSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)

            if let pizza = featured {
                FeaturedCard(pizza: pizza, namespace: animation, isSource: selectedPizza?.id != pizza.id || !showDetail)
                    .matchedGeometryEffect(id: pizza.id, in: animation)
                    .opacity(selectedPizza?.id == pizza.id && showDetail ? 0 : 1)
                    .scaleEffect(selectedPizza?.id == pizza.id && showDetail ? 1.04 : 1)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.65, dampingFraction: 0.78, blendDuration: 0.25)) {
                            selectedPizza = pizza
                            showDetail = true
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
            }

            if !grid.isEmpty {
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 12
                ) {
                    ForEach(grid) { pizza in
                        MiniCard(pizza: pizza, namespace: animation, isSource: selectedPizza?.id != pizza.id || !showDetail) {
                            cartManager.addToCart(pizza, size: .medium)
                        }
                        .matchedGeometryEffect(id: pizza.id, in: animation)
                        .opacity(selectedPizza?.id == pizza.id && showDetail ? 0 : 1)
                        .scaleEffect(selectedPizza?.id == pizza.id && showDetail ? 1.04 : 1)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.65, dampingFraction: 0.78, blendDuration: 0.25)) {
                                selectedPizza = pizza
                                showDetail = true
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }

            FreeDeliveryBanner()
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
        }
    }

    
// MARK: - Featured Card
    private struct FeaturedCard: View {
        let pizza: Pizza
        var namespace: Namespace.ID
        var isSource: Bool

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                
                ZStack(alignment: .topLeading) {
                    FoodImage(imageName: pizza.imageName)
                        .frame(height: 180)
                        .clipped()
                        .matchedGeometryEffect(
                            id: "\(pizza.id)-image",
                            in: namespace,
                            isSource: isSource
                        )
                }
                .clipShape(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                )

                VStack(alignment: .leading, spacing: 6) {
                    if let badge = pizza.badge {
                        Text(badge)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.appOrange)
                    }

                    Text(pizza.name)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.appNavy)

                    Text(pizza.description)
                        .font(.subheadline)
                        .foregroundStyle(Color.appSecondary)

                    HStack {
                        Text(String(format: "$%.2f", pizza.basePrice))
                            .font(.title3.weight(.bold))
                            .foregroundStyle(Color.appNavy)

                        Spacer()

                        Image(systemName: "plus")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.appNavy)
                            .clipShape(Circle())
                    }
                    .padding(.top, 4)
                }
                .padding(16)
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white)
                    .matchedGeometryEffect(
                        id: "\(pizza.id)-bg",
                        in: namespace,
                        isSource: isSource
                    )
            )
        }
    }
    
    
// MARK: - Mini Card (grid)
    private struct MiniCard: View {
        let pizza: Pizza
        var namespace: Namespace.ID
        var isSource: Bool
        let onAdd: () -> Void

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                FoodImage(imageName: pizza.imageName)
                    .frame(height: 110)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .matchedGeometryEffect(
                        id: "\(pizza.id)-image",
                        in: namespace,
                        isSource: isSource
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(pizza.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.appNavy)
                        .lineLimit(1)
                    Text(pizza.description)
                        .font(.caption)
                        .foregroundStyle(Color.appSecondary)
                        .lineLimit(1)
                    HStack {
                        Text(String(format: "$%.2f", pizza.basePrice))
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color.appNavy)
                        Spacer()
                        Button(action: onAdd) {
                            Image(systemName: "plus")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 26, height: 26)
                                .background(Color.appOrange)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 2)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
            }
            .cardStyle(radius: 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white)
                    .matchedGeometryEffect(
                        id: "\(pizza.id)-bg",
                        in: namespace,
                        isSource: isSource
                    )
            )

        }
    }
    
}



// MARK: - Header Section
private var headerSection: some View {
    VStack(alignment: .leading, spacing: 0) {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("What makes the")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.appNavy)
                Text("perfect pizza?")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.appOrange)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 18)
    }
}



// MARK: - Category Pill
private struct CategoryPill: View {
    let category: PizzaCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.sfSymbol).font(.caption)
                Text(category.rawValue).font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 18).padding(.vertical, 10)
            .background(isSelected ? Color.appNavy : Color.appCard)
            .foregroundStyle(isSelected ? Color.white : Color.appNavy)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(isSelected ? 0 : 0.05), radius: 4, x: 0, y: 2)
        }
    }
}




// MARK: - Free Delivery Banner
private struct FreeDeliveryBanner: View {
    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "truck.box.fill").foregroundStyle(.white)
                    Text("Free Delivery!")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                }
                Text("On your first order today\nover $20")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.82))
                Button("Claim Now") { }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.appNavy)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 9)
                    .background(Color.appOrange)
                    .clipShape(Capsule())
                    .padding(.top, 2)
            }
            Spacer()
            Image(systemName: "box.truck.fill")
                .font(.system(size: 56))
                .foregroundStyle(.white.opacity(0.12))
        }
        .padding(20)
        .background(Color.appNavy)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}



#Preview {
    HomeView()
}
