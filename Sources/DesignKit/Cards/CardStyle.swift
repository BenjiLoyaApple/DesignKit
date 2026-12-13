import SwiftUI

public enum CardStyle: Sendable {
    case glass
    case outlined
}

extension View {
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
