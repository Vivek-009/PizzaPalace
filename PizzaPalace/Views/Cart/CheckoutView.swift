//
//  CheckoutView.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI
import MapKit

struct CheckoutView: View {
    @EnvironmentObject var cartManager: CartManager
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToTracking = false
    @State private var placedOrder: PlacedOrder? = nil

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Nav Bar ──────────────────────────────────────────────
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
                    Text("My Order")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.appNavy)
                    Spacer()
                    Button { } label: {
                        Image(systemName: "trash")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.red)
                            .padding(10)
                            .background(Color.red.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 4)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {

                        // ── Map Preview ──────────────────────────────────
                        MapPreview()
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .padding(.horizontal, 20)

                        // ── Order Confirmation heading ───────────────────
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 0) {
                                Text("Order ")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(Color.appNavy)
                                Text("confirmation")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(Color.appOrange)
                            }
                        }
                        .padding(.horizontal, 20)

                        // ── Payment Methods ──────────────────────────────
                        VStack(spacing: 10) {
                            ForEach(Array(cartManager.paymentCards.enumerated()), id: \.element.id) { idx, card in
                                PaymentRow(card: card,
                                           isSelected: cartManager.selectedPaymentIndex == idx) {
                                    withAnimation(.spring(response: 0.3)) {
                                        cartManager.selectedPaymentIndex = idx
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // ── Delivery Address ─────────────────────────────
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Delivery address")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.appSecondary)

                            HStack(spacing: 14) {
                                ZStack {
                                    Color.appLightBlue
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundStyle(Color.appOrange)
                                }
                                .frame(width: 42, height: 42)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(cartManager.deliveryCity)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(Color.appNavy)
                                    Text(cartManager.deliveryStreet)
                                        .font(.caption)
                                        .foregroundStyle(Color.appSecondary)
                                }
                                Spacer()
                                Button { } label: {
                                    Image(systemName: "pencil")
                                        .foregroundStyle(Color.appOrange)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        Divider().padding(.horizontal, 20)

                        // ── Estimated Time ───────────────────────────────
                        HStack {
                            Text("Estimated delivery time :")
                                .font(.subheadline)
                                .foregroundStyle(Color.appSecondary)
                            Spacer()
                            Text("25–30 min")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Color.appNavy)
                        }
                        .padding(.horizontal, 20)

                        Divider().padding(.horizontal, 20)

                        // ── Total + Place Order ──────────────────────────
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
                            Button {
                                let order = cartManager.placeOrder()
                                placedOrder = order
                                navigateToTracking = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "cart.fill")
                                        .foregroundStyle(Color.appOrange)
                                    Text("Place order")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(.white)
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 15)
                                .background(Color.appNavy)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                    .padding(.top, 12)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToTracking) {
            if let order = placedOrder {
                TrackOrderView(order: order)
            }
        }
    }
}

// MARK: - Map Preview (static MapKit snapshot)
private struct MapPreview: View {
    // Warsaw coordinates
    private let region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 52.2297, longitude: 21.0122),
        span:   MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )

    var body: some View {
        Map(coordinateRegion: .constant(region),
            interactionModes: [],
            annotationItems: [MapPin(coordinate: CLLocationCoordinate2D(latitude: 52.2297, longitude: 21.0122))]) { pin in
            MapMarker(coordinate: pin.coordinate, tint: Color.appOrange)
        }
    }
}

private struct MapPin: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}

// MARK: - Payment Row
private struct PaymentRow: View {
    let card: PaymentCard
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    (isSelected ? Color.appNavy : Color.appLightBlue)
                    Image(systemName: card.sfSymbol)
                        .foregroundStyle(isSelected ? .white : Color.appNavy)
                }
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(card.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(isSelected ? .white : Color.appNavy)
                    Text(card.maskedNumber)
                        .font(.caption)
                        .foregroundStyle(isSelected ? .white.opacity(0.7) : Color.appSecondary)
                }
                Spacer()

                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.appOrange : Color.appBorder, lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(Color.appOrange)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(16)
            .background(isSelected ? Color.appNavy : Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
    }
}
