//
//  TrackOrderView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI
import MapKit

struct TrackOrderView: View {
    @Environment(\.dismiss) private var dismiss
    @State var order: PlacedOrder
    @State private var animateStep: Bool = false

    @State private var currentStatus: OrderStatus = .placed
    private let allSteps: [OrderStatus] = [.placed, .confirmed, .preparing, .onTheWay, .delivered]

    var body: some View {
        
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {

                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color.appNavy)
                            .padding(10)
                            .background(Color.appLightBlue)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("Track Order")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.appNavy)
                    Spacer()

                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        TrackingMap()
                            .frame(height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .padding(.horizontal, 20)

                        HStack(spacing: 14) {
                            ZStack {
                                Color.appOrange.opacity(0.15)
                                Image(systemName: "clock.fill")
                                    .foregroundStyle(Color.appOrange)
                            }
                            .frame(width: 48, height: 48)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Estimated Arrival")
                                    .font(.caption)
                                    .foregroundStyle(Color.appSecondary)
                                Text("\(order.estimatedMinutes)–\(order.estimatedMinutes + 5) min")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(Color.appNavy)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("Order total")
                                    .font(.caption)
                                    .foregroundStyle(Color.appSecondary)
                                Text(String(format: "$%.2f", order.total))
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(Color.appNavy)
                            }
                        }
                        .padding(16)
                        .cardStyle()
                        .padding(.horizontal, 20)

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Order Status")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(Color.appNavy)

                            VStack(spacing: 0) {
                                ForEach(Array(allSteps.enumerated()), id: \.element) { idx, step in
                                    StatusStep(
                                        step: step,
                                        isCompleted: step.stepIndex <= currentStatus.stepIndex,
                                        isCurrent:   step == currentStatus,
                                        isLast:      idx == allSteps.count - 1
                                    )
                                }
                            }
                        }
                        .padding(20)
                        .cardStyle()
                        .padding(.horizontal, 20)

                        VStack(alignment: .leading, spacing: 14) {
                            Text("Your Items")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(Color.appNavy)

                            ForEach(order.items) { item in
                                HStack(spacing: 12) {
                                    FoodImage(imageName: item.pizza.imageName)
                                        .frame(width: 52, height: 52)
                                        .clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.pizza.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(Color.appNavy)
                                        Text("× \(item.quantity)  ·  \(item.selectedSize.rawValue)")
                                            .font(.caption)
                                            .foregroundStyle(Color.appSecondary)
                                    }
                                    Spacer()
                                    Text(String(format: "$%.2f", item.totalPrice))
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(Color.appNavy)
                                }
                            }
                        }
                        .padding(20)
                        .cardStyle()
                        .padding(.horizontal, 20)

                        HStack(spacing: 14) {
                            ZStack {
                                Color.appLightBlue
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundStyle(Color.appOrange)
                            }
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Delivery address")
                                    .font(.caption)
                                    .foregroundStyle(Color.appSecondary)
                                Text(order.deliveryAddress)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.appNavy)
                            }
                            Spacer()
                        }
                        .padding(16)
                        .cardStyle()
                        .padding(.horizontal, 20)

                        PrimaryButton("Back to Home", icon: "house.fill") {
                            NotificationCenter.default.post(name: .switchToCart, object: nil)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                    .padding(.top, 4)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            currentStatus = order.status
            simulateProgression()
        }
    }

    private func simulateProgression() {
        guard currentStatus != .delivered else { return }
        let next = allSteps.first { $0.stepIndex > currentStatus.stepIndex }
        guard let next else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation(.easeInOut(duration: 0.5)) {
                currentStatus = next
            }
            simulateProgression()
        }
    }
}

// MARK: - Tracking Map
private struct TrackingMap: View {
    private let region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 52.2297, longitude: 21.0122),
        span:   MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
    )
    var body: some View {
        Map(coordinateRegion: .constant(region), interactionModes: [],
            annotationItems: [
                TrackPin(coord: CLLocationCoordinate2D(latitude: 52.2297, longitude: 21.0122), tint: .orange),
                TrackPin(coord: CLLocationCoordinate2D(latitude: 52.2310, longitude: 21.0050), tint: .blue)
            ]) { pin in
            MapMarker(coordinate: pin.coord, tint: pin.tint)
        }
    }
}

private struct TrackPin: Identifiable {
    let id = UUID()
    let coord: CLLocationCoordinate2D
    let tint: Color
}

// MARK: - Status Step
private struct StatusStep: View {
    let step: OrderStatus
    let isCompleted: Bool
    let isCurrent: Bool
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? Color.appNavy : Color.appLightBlue)
                        .frame(width: 36, height: 36)
                    Image(systemName: step.sfSymbol)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(isCompleted ? .white : Color.appSecondary)
                }
                if !isLast {
                    Rectangle()
                        .fill(isCompleted ? Color.appNavy : Color.appBorder)
                        .frame(width: 2, height: 36)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(step.rawValue)
                    .font(.subheadline.weight(isCurrent ? .bold : .regular))
                    .foregroundStyle(isCompleted ? Color.appNavy : Color.appSecondary)
                if isCurrent {
                    Text("In progress…")
                        .font(.caption)
                        .foregroundStyle(Color.appOrange)
                }
            }
            .padding(.top, 8)
            Spacer()
        }
    }
}
