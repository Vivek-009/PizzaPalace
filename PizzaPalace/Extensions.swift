//
//  Extensions.swift
//  PizzaPalace
//
//  Vivek Limbani
//

import SwiftUI


extension Notification.Name {
    static let switchToCart   = Notification.Name("switchToCart")
    static let switchToOrders = Notification.Name("switchToOrders")
}

// MARK: - Color Hex Init
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 255, 255, 255)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }

    // MARK: - Design System Colors
    static let appBackground   = Color(hex: "F0F4F8")
    static let appNavy         = Color(hex: "0D1B2A")
    static let appOrange       = Color(hex: "E8A020")
    static let appCard         = Color.white
    static let appSecondary    = Color(hex: "8B9BB4")
    static let appLightBlue    = Color(hex: "EEF2F8")
    static let appBorder       = Color(hex: "E2E8F0")
}

// MARK: - Card Modifier
struct CardModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .background(Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func cardStyle(radius: CGFloat = 16) -> some View {
        modifier(CardModifier(cornerRadius: radius))
    }
}

// MARK: - Food Image View
struct FoodImage: View {
    let imageName: String
    var contentMode: ContentMode = .fill

    var body: some View {
        if UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else {
            ZStack {
                LinearGradient(
                    colors: [Color.appOrange.opacity(0.15), Color.appLightBlue],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "fork.knife")
                    .font(.largeTitle)
                    .foregroundStyle(Color.appOrange.opacity(0.5))
            }
        }
    }
}

// MARK: - Quantity Stepper
struct QuantityStepper: View {
    let quantity: Int
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onDecrement) {
                Image(systemName: "minus")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.appNavy)
                    .frame(width: 32, height: 32)
                    .background(Color.appLightBlue)
                    .clipShape(Circle())
            }
            Text("\(quantity)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(Color.appNavy)
                .frame(minWidth: 20)
            Button(action: onIncrement) {
                Image(systemName: "plus")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(Color.appOrange)
                    .clipShape(Circle())
            }
        }
    }
}

// MARK: - Primary Button
struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.appOrange)
                }
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.appNavy)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }
}
