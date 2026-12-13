import SwiftUI

/// A button style that leaves the label as it is and shrinks it slightly while pressed.
///
/// On macOS the label also grows a little on hover. Use it through ``SwiftUI/ButtonStyle/pressable``
/// for cards and other custom content that acts as a button.
public struct PressableButtonStyle: ButtonStyle {
    /// Creates a pressable button style.
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        PressableLabel(configuration: configuration)
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
    /// A style that shrinks the label slightly while pressed.
    ///
    /// ```swift
    /// Button { open(car) } label: {
    ///     CarCard(car: car)
    /// }
    /// .buttonStyle(.pressable)
    /// ```
    public static var pressable: PressableButtonStyle {
        PressableButtonStyle()
    }
}

private struct PressableLabel: View {
    let configuration: ButtonStyleConfiguration

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false

    var body: some View {
        configuration.label
            #if os(macOS)
            .compositingGroup()
            #endif
            .scaleEffect(scale)
            .animation(.smooth, value: configuration.isPressed)
            .animation(.easeInOut(duration: 0.16), value: isHovered)
            .onHover { isHovered = $0 }
    }

    private var scale: CGFloat {
        if configuration.isPressed {
            #if os(macOS)
            return 0.98
            #else
            return 0.93
            #endif
        }
        return isHovered && !reduceMotion ? 1.015 : 1
    }
}

#Preview {
    Button {} label: {
        Text("Pressable card")
            .padding(40)
            .card()
    }
    .buttonStyle(.pressable)
    .padding()
}
