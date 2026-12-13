import SwiftUI

extension View {
    /// Runs a soft light band across the view, to show that its content is loading.
    ///
    /// Apply it to placeholder shapes. Unlike ``SwiftUICore/View/skeleton(isRedacted:)``, it doesn't redact the content.
    ///
    /// - Parameter isActive: Whether the band moves.
    public func shimmer(_ isActive: Bool = true) -> some View {
        modifier(ShimmerEffect(isActive: isActive))
    }
}

private struct ShimmerEffect: ViewModifier {
    let isActive: Bool

    @State private var start = Date()

    func body(content: Content) -> some View {
        TimelineView(.animation(paused: !isActive)) { timeline in
            let time = isActive ? timeline.date.timeIntervalSince(start) : 0

            content
                .visualEffect { view, proxy in
                    view.colorEffect(
                        ShaderLibrary.bundle(.module).designKitShimmer(
                            .float(Float(time)),
                            .float2(Float(proxy.size.width), Float(proxy.size.height)),
                            .float(Float(Angle.degrees(28).radians)),
                            .float(44),
                            .float(0.78),
                            .color(.primary.opacity(0.05)),
                            .color(.primary.opacity(0.1))
                        )
                    )
                }
        }
    }
}

#Preview {
    HStack(spacing: 14) {
        Circle()
            .frame(width: 44, height: 44)
        VStack(alignment: .leading, spacing: 7) {
            RoundedRectangle(cornerRadius: 3)
                .frame(width: 120, height: 13)
            RoundedRectangle(cornerRadius: 3)
                .frame(width: 170, height: 11)
        }
    }
    .foregroundStyle(.primary.opacity(0.05))
    .shimmer()
    .padding()
}
