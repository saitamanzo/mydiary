import SwiftUI

// Centralized theme and reusable UI components
enum AppTheme {
    static let gradient = LinearGradient(colors: [Color.blue.opacity(0.9), Color.purple.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let cardBackground: AnyShapeStyle = AnyShapeStyle(.regularMaterial)
    static let subtleShadow = Color.black.opacity(0.08)
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .background(AppTheme.gradient)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: AppTheme.subtleShadow, radius: 10, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.bold())
            .foregroundColor(.accentColor)
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.accentColor.opacity(0.35), lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.accentColor.opacity(configuration.isPressed ? 0.08 : 0.05))
                    )
            )
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: AppTheme.subtleShadow, radius: 10, x: 0, y: 8)
    }
}

extension View {
    func appCard() -> some View { self.modifier(CardModifier()) }
}

struct Chip: View {
    let text: String
    var isSelected: Bool = false
    var action: (() -> Void)?
    var body: some View {
        Button(action: { action?() }) {
            HStack(spacing: 8) {
                Text(text)
                    .font(.caption.bold())
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
            }
            .background(
                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(isSelected ? AnyShapeStyle(AppTheme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.12)))
            )
            .foregroundColor(isSelected ? .white : .primary)
            .overlay(
                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .stroke(Color.secondary.opacity(0.2), lineWidth: isSelected ? 0 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

extension Color {
    init?(hex: String) {
        var h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        if h.count == 6 { h = "FF" + h }
        guard h.count == 8 else { return nil }
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a = Double((int >> 24) & 0xff) / 255
        let r = Double((int >> 16) & 0xff) / 255
        let g = Double((int >> 8) & 0xff) / 255
        let b = Double(int & 0xff) / 255
        self = Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

struct MethodPill: View {
    let method: PaymentMethod
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: method.iconName)
            Text(method.displayName)
        }
        .font(.caption.bold())
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 999, style: .continuous)
                .fill((Color(hex: method.colorHex) ?? .gray).opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 999, style: .continuous)
                .stroke((Color(hex: method.colorHex) ?? .gray).opacity(0.35), lineWidth: 1)
        )
        .foregroundColor(Color(hex: method.colorHex) ?? .gray)
    }
}

// Simple bottom toast banner
struct ToastView: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.footnote.bold())
            .foregroundColor(.white)
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(.ultraThinMaterial.opacity(0.2))
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.black.opacity(0.7))
            )
            .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 6)
    }
}
