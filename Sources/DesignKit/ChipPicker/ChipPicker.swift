import SwiftUI

/// How a ``ChipPicker`` shows its chips.
public enum ChipPickerStyle: Sendable {
    /// Every chip is glass, and the selected one is filled.
    case glass
    /// Only the selected chip has a filled capsule behind it.
    case plain
}

/// A row of chips that picks one option, and scrolls sideways when the options don't fit.
///
/// The selection indicator moves between chips with an animation, and the selected chip
/// scrolls into view. The size follows `controlSize`.
///
/// ```swift
/// ChipPicker(CarCategory.allCases, selection: $category) { category in
///     Text(category.title)
/// }
/// ```
public struct ChipPicker<Option: Hashable, Label: View>: View {
    private let options: [Option]
    @Binding private var selection: Option
    private let style: ChipPickerStyle
    private let label: (Option) -> Label

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.controlSize) private var controlSize
    @Environment(\.colorScheme) private var colorScheme
    @State private var hovered: Option?
    @Namespace private var chips

    public init(
        /// Creates a chip picker.
        ///
        /// - Parameters:
        ///   - options: The options, in the order they're shown.
        ///   - selection: The selected option.
        ///   - style: How the chips are shown.
        ///   - label: The content of the chip for an option.
        _ options: [Option],
        selection: Binding<Option>,
        style: ChipPickerStyle = .glass,
        @ViewBuilder label: @escaping (Option) -> Label
    ) {
        self.options = options
        self._selection = selection
        self.style = style
        self.label = label
    }

    private var selectionAnimation: Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.26)
    }

    private let hoverAnimation = Animation.easeInOut(duration: 0.16)

    public var body: some View {
        ScrollViewReader { scrollView in
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(options, id: \.self) { option in
                        chip(for: option)
                            .matchedGeometryEffect(id: option, in: chips)
                            .id(option)
                    }
                }
                .background {
                    indicator
                }
                .padding(3)
            }
            .scrollIndicators(.hidden)
            .onChange(of: selection, initial: true) {
                withAnimation(selectionAnimation) {
                    scrollView.scrollTo(selection, anchor: .center)
                }
            }
        }
        #if os(iOS)
        .sensoryFeedback(.selection, trigger: selection)
        #endif
    }

    private func chip(for option: Option) -> some View {
        Button {
            selection = option
        } label: {
            label(option)
                .font(font)
                .foregroundStyle(foreground(isSelected: option == selection))
                .lineLimit(1)
                .fixedSize()
                .animation(selectionAnimation, value: selection)
                .scaleEffect(hoverScale(for: option))
                .animation(hoverAnimation, value: hovered)
                .padding(.horizontal, metrics.horizontal)
                .frame(minHeight: metrics.height)
                .contentShape(.interaction, .capsule)
        }
        .buttonStyle(.plain)
        .onHover { isHovered in
            if isHovered {
                hovered = option
            } else if hovered == option {
                hovered = nil
            }
        }
    }

    @ViewBuilder
    private var indicator: some View {
        switch style {
        case .glass:
            GlassEffectContainer(spacing: 0) {
                ZStack {
                    ForEach(options, id: \.self) { option in
                        glassCapsule(for: option)
                            .opacity(option == selection ? 0 : 1)
                    }
                    glassCapsule(for: selection, isSelected: true)
                }
                .animation(selectionAnimation, value: selection)
            }
            .allowsHitTesting(false)
        case .plain:
            Capsule()
                .fill(.primary)
                .scaleEffect(hoverScale(for: selection))
                .animation(hoverAnimation, value: hovered)
                .matchedGeometryEffect(id: selection, in: chips, isSource: false)
                .animation(selectionAnimation, value: selection)
                .allowsHitTesting(false)
        }
    }

    private func glassCapsule(for option: Option, isSelected: Bool = false) -> some View {
        Color.clear
            .glassEffect(.regular.tint(isSelected ? Color.primary : nil), in: .capsule)
            .scaleEffect(hoverScale(for: option))
            .animation(hoverAnimation, value: hovered)
            .matchedGeometryEffect(id: option, in: chips, isSource: false)
    }

    private func foreground(isSelected: Bool) -> Color {
        if isSelected {
            return colorScheme == .dark ? .black : .white
        }
        return style == .glass ? .primary : .secondary
    }

    private func hoverScale(for option: Option) -> CGFloat {
        !reduceMotion && hovered == option ? 1.03 : 1
    }

    private var font: Font {
        switch controlSize {
        case .mini, .small: .footnote.weight(.medium)
        default: .callout.weight(.medium)
        }
    }

    private var metrics: (horizontal: CGFloat, height: CGFloat) {
        switch controlSize {
        case .mini, .small: (10, 28)
        default: (14, 36)
        }
    }
}

#Preview {
    @Previewable @State var glass = "All"
    @Previewable @State var plain: String? = nil
    let options = ["All", "Economy", "Luxury", "Sports", "Supercar", "Electric"]

    VStack(alignment: .leading, spacing: 24) {
        ChipPicker(options, selection: $glass) { Text($0) }

        ChipPicker([nil] + options.dropFirst().map(Optional.some), selection: $plain, style: .plain) { option in
            Text(option ?? "All")
        }

        ChipPicker(options, selection: $glass) { Text($0) }
            .controlSize(.small)
    }
    .padding()
}
