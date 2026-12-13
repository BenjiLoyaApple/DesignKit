import SwiftUI

public struct PressableButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        PressableLabel(configuration: configuration)
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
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
