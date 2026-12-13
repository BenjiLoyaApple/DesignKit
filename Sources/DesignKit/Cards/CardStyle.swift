import SwiftUI

/// The surface of a ``Card``.
public enum CardStyle: Sendable {
    /// Liquid Glass.
    case glass
    /// The background color with a hairline border.
    case outlined
}

extension View {
    /// Puts the view on a card surface and clips it to rounded corners.
    ///
    /// Use it when a view needs the card's look without ``Card``'s padding and layout,
    /// such as a photo that fills the card.
    ///
    /// - Parameters:
    ///   - style: The surface.
    ///   - cornerRadius: The radius of the corners.
    public func card(_ style: CardStyle = .glass, cornerRadius: CGFloat = 16) -> some View {
        modifier(CardSurface(style: style, shape: RoundedRectangle(cornerRadius: cornerRadius)))
    }
}

private struct CardSurface: ViewModifier {
    let style: CardStyle
    let shape: RoundedRectangle

    @Environment(\.pixelLength) private var pixelLength

    func body(content: Content) -> some View {
        let clipped = content
            .clipShape(shape)
            .contentShape(.interaction, shape)

        switch style {
        case .glass:
            #if os(macOS)
            clipped
                .glassEffect(.regular, in: shape)
                .clipShape(shape)
            #else
            clipped
                .glassEffect(.regular, in: shape)
            #endif
        case .outlined:
            clipped
                .background(.background, in: shape)
                .overlay {
                    shape
                        .strokeBorder(.primary.opacity(0.12), lineWidth: pixelLength)
                        .allowsHitTesting(false)
                }
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        Color.blue
            .frame(width: 160, height: 100)
            .card()

        Color.orange
            .frame(width: 160, height: 100)
            .card(.outlined, cornerRadius: 24)
    }
    .padding()
}
