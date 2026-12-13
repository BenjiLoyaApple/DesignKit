import SwiftUI

/// A number that rolls to its new value when it changes, and counts up when it appears.
///
/// It doesn't animate when Reduce Motion is on or while the view is redacted.
///
/// ```swift
/// AnimatedNumberText(value: points) { $0.formatted() }
/// ```
public struct AnimatedNumberText: View {
    private let value: Int
    private let format: (Int) -> String
    private let appearanceOffset: Int
    private let appearanceAnimation: Animation
    private let updateAnimation: Animation
    private let waitsForScrollVisibility: Bool

    public init(
        /// Creates an animated number.
        ///
        /// - Parameters:
        ///   - value: The number to show.
        ///   - format: Turns the number into text, such as money or a count with a unit.
        ///   - appearanceOffset: How far below `value` the count starts when the view appears. Pass `0` to show `value` at once.
        ///   - appearanceAnimation: The animation of the count when the view appears.
        ///   - updateAnimation: The animation when `value` changes.
        ///   - waitsForScrollVisibility: Whether the count waits until the view is scrolled into sight.
        value: Int,
        format: @escaping (Int) -> String,
        appearanceOffset: Int = 600,
        appearanceAnimation: Animation = .snappy(duration: 0.4, extraBounce: 0.1),
        updateAnimation: Animation = .spring(response: 0.4, dampingFraction: 0.9),
        waitsForScrollVisibility: Bool = false
    ) {
        self.value = value
        self.format = format
        self.appearanceOffset = appearanceOffset
        self.appearanceAnimation = appearanceAnimation
        self.updateAnimation = updateAnimation
        self.waitsForScrollVisibility = waitsForScrollVisibility
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.redactionReasons) private var redactionReasons
    @State private var displayedValue: Int?
    @State private var isVisible = false

    private var canAnimate: Bool {
        !reduceMotion && !redactionReasons.contains(.placeholder)
    }

    private var animationTarget: Int? {
        guard canAnimate, !waitsForScrollVisibility || isVisible || displayedValue != nil else {
            return nil
        }
        return value
    }

    public var body: some View {
        let target = animationTarget
        let number = target == nil ? value : displayedValue ?? initialDisplayedValue

        Text(format(number))
            .contentTransition(canAnimate ? .numericText(value: Double(number)) : .identity)
            .monospacedDigit()
            .accessibilityLabel(Text(format(value)))
            .onScrollVisibilityChange(threshold: 0.15) { visible in
                if waitsForScrollVisibility {
                    isVisible = visible
                }
            }
            .task(id: target) {
                guard let target else {
                    displayedValue = nil
                    return
                }

                if displayedValue == nil {
                    await Task.yield()
                    guard !Task.isCancelled else { return }
                    withAnimation(appearanceAnimation) {
                        displayedValue = target
                    }
                } else {
                    withAnimation(updateAnimation) {
                        displayedValue = target
                    }
                }
            }
    }

    private var initialDisplayedValue: Int {
        guard appearanceOffset > 0 else { return value }

        if value >= 0 {
            return max(0, value - appearanceOffset)
        } else {
            return min(0, value + appearanceOffset)
        }
    }
}

#Preview("AnimatedNumberText") {
    @Previewable @State var amount = 5_200
    @Previewable @State var resetID = UUID()

    VStack(alignment: .leading, spacing: 24) {
        AnimatedNumberText(value: amount, format: { $0.formatted(.currency(code: "USD")) })
            .font(.system(size: 34, weight: .bold))
            .id(resetID)

        HStack(spacing: 12) {
            Button("Update value") {
                amount = Int.random(in: 1_000...500_000)
            }

            Button("Replay appearance") {
                resetID = UUID()
            }
        }
        .buttonStyle(.bordered)
    }
    .padding()
}
