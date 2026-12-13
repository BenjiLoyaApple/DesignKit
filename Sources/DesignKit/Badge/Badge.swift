import SwiftUI

public enum BadgeStyle: Sendable {
    case tinted
    case neutral
}

public struct Badge: View {
    private let title: Text
    private let systemImage: String?
    private let style: BadgeStyle

    @Environment(\.controlSize) private var controlSize
    @Environment(\.font) private var font

    public init(_ titleKey: LocalizedStringKey, systemImage: String? = nil, style: BadgeStyle = .tinted) {
        self.title = Text(titleKey)
        self.systemImage = systemImage
        self.style = style
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String? = nil, style: BadgeStyle = .tinted) {
        self.title = Text(title)
        self.systemImage = systemImage
        self.style = style
    }

    public var body: some View {
        HStack(spacing: metrics.iconSpacing) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            title
        }
        .font(font ?? metrics.font)
        .lineLimit(1)
        .padding(.horizontal, metrics.horizontalPadding)
        .padding(.vertical, metrics.verticalPadding)
        .modifier(BadgeSurface(style: style))
    }

    private var metrics: (font: Font, horizontalPadding: CGFloat, verticalPadding: CGFloat, iconSpacing: CGFloat) {
        switch controlSize {
        case .mini, .small: (.caption.weight(.medium), 7, 2, 4)
        case .large, .extraLarge: (.footnote, 16, 9, 6)
        default: (.caption.weight(.medium), 12, 7, 5)
        }
    }
}

private struct BadgeSurface: ViewModifier {
    let style: BadgeStyle

    func body(content: Content) -> some View {
        switch style {
        case .tinted:
            content
                .foregroundStyle(.tint)
                .background(.tint.opacity(0.14), in: .capsule)
        case .neutral:
            content
                .background(.secondary.opacity(0.07), in: .capsule)
                .overlay {
                    Capsule()
                        .strokeBorder(.white.opacity(0.2), lineWidth: 0.3)
                }
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        HStack {
            Badge("Confirmed")
                .tint(.purple)
            Badge("Active")
                .tint(.blue)
            Badge("Canceled")
                .tint(.red)
        }
        .controlSize(.small)

        HStack {
            Badge("Luxury", systemImage: "star.fill", style: .neutral)
                .foregroundStyle(.orange)
            Badge("620 hp", systemImage: "bolt.fill", style: .neutral)
            Badge("Available")
                .tint(.green)
        }

        HStack {
            Badge("Automatic", style: .neutral)
            Badge("5 seats", style: .neutral)
            Badge("New York", style: .neutral)
        }
        .controlSize(.large)
        .tracking(1.3)
    }
    .padding()
}
