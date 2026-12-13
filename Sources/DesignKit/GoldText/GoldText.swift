import SwiftUI

public struct GoldText: View {
    private let text: Text

    @State private var start = Date()

    public init(_ titleKey: LocalizedStringKey) {
        self.text = Text(titleKey)
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S) {
        self.text = Text(title)
    }

    public var body: some View {
        TimelineView(.animation) { timeline in
            let time = Float(timeline.date.timeIntervalSince(start))

            text
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(.clear)
                .overlay {
                    Rectangle()
                        .fill(.white)
                        .compositingGroup()
                        .colorEffect(
                            ShaderLibrary.bundle(.module).designKitGoldFoil(
                                .float(time),
                                .float(1.0),
                                .float(0.4),
                                .float(0.009),
                                .float(0.12),
                                .float(1.1)
                            )
                        )
                        .mask {
                            text
                                .fixedSize(horizontal: false, vertical: true)
                        }
                }
                .shadow(color: .black.opacity(0.2), radius: 5, x: 3, y: 3)
        }
    }
}

#Preview {
    GoldText("360 Luxury")
        .font(.system(size: 50, weight: .bold, design: .serif))
        .padding()
}
