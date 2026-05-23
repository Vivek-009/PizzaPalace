//
//  OrdersView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var cartManager: CartManager

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Text("My Orders")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appNavy)
                Spacer()
                Text("\(cartManager.placedOrders.count) orders")
                    .font(.caption)
                    .foregroundStyle(Color.appSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.appLightBlue)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)

            if cartManager.placedOrders.isEmpty {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "shippingbox")
                        .font(.system(size: 64))
                        .foregroundStyle(Color.appSecondary.opacity(0.4))
                    Text("No orders yet")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.appNavy)
                    Text("Place your first order and\ntrack it here in real time!")
                        .font(.subheadline)
                        .foregroundStyle(Color.appSecondary)
                        .multilineTextAlignment(.center)
                    Button {
                        NotificationCenter.default.post(name: .switchToCart, object: nil)
                    } label: {
                        Text("Start Ordering")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 13)
                            .background(Color.appNavy)
                            .clipShape(Capsule())
                    }
                    .padding(.top, 4)
                }
                Spacer()

            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        ForEach(cartManager.placedOrders) { order in
                            NavigationLink(destination: TrackOrderView(order: order)) {
                                OrderCard(order: order)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.appBackground)
        .navigationBarHidden(true)
    }
}

// MARK: - Order Card
private struct OrderCard: View {
    let order: PlacedOrder

    private var statusColor: Color {
        switch order.status {
        case .delivered:  return .green
        case .onTheWay:   return Color.appOrange
        case .preparing:  return .blue
        default:          return Color.appSecondary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Order #\(String(order.id.uuidString.prefix(8)).uppercased())")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.appNavy)
                    Text(order.date, style: .date)
                        .font(.caption)
                        .foregroundStyle(Color.appSecondary)
                }
                Spacer()
                Text(order.status.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.12))
                    .clipShape(Capsule())
            }

            Divider()

            VStack(spacing: 8) {
                ForEach(order.items.prefix(3)) { item in
                    HStack(spacing: 10) {
                        FoodImage(imageName: item.pizza.imageName)
                            .frame(width: 44, height: 44)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        Text(item.pizza.name)
                            .font(.subheadline)
                            .foregroundStyle(Color.appNavy)
                        Spacer()
                        Text("×\(item.quantity)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.appSecondary)
                    }
                }
                if order.items.count > 3 {
                    Text("+\(order.items.count - 3) more items")
                        .font(.caption)
                        .foregroundStyle(Color.appSecondary)
                }
            }

            Divider()

            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(Color.appOrange)
                        .font(.caption)
                    Text(order.deliveryAddress)
                        .font(.caption)
                        .foregroundStyle(Color.appSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Text(String(format: "$%.2f", order.total))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.appNavy)
            }

            HStack {
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "location.fill")
                        .font(.caption.weight(.bold))
                    Text("Track Order")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(Color.appNavy)
                .clipShape(Capsule())
            }
        }
        .padding(16)
        .cardStyle()
    }
}
