import SwiftUI

/// How a ``Badge`` is filled.
public enum BadgeStyle: Sendable {
    /// Text and a light background in the tint color.
    case tinted
    /// Primary text on a faint gray capsule with a thin outline.
    case neutral
}

/// A small capsule label for a status, a count or a tag.
///
/// The size follows `controlSize`, the color follows `tint`, and a `font` you set wins over the default.
///
/// ```swift
/// Badge("Available", systemImage: "checkmark.circle.fill")
///     .tint(.green)
///
/// Badge("Automatic", style: .neutral)
///     .controlSize(.small)
/// ```
public struct Badge: View {
    private let title: Text
    private let systemImage: String?
    private let style: BadgeStyle

    @Environment(\.controlSize) private var controlSize
    @Environment(\.font) private var font

    /// Creates a badge with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: The title's key in your string catalog.
    ///   - systemImage: The name of an SF Symbol shown before the title.
    ///   - style: How the badge is filled.
    public init(_ titleKey: LocalizedStringKey, systemImage: String? = nil, style: BadgeStyle = .tinted) {
        self.title = Text(titleKey)
        self.systemImage = systemImage
        self.style = style
    }

    /// Creates a badge with a title shown as it is, without localization.
    ///
    /// - Parameters:
    ///   - title: The text to show, such as a name or a number.
    ///   - systemImage: The name of an SF Symbol shown before the title.
    ///   - style: How the badge is filled.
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
