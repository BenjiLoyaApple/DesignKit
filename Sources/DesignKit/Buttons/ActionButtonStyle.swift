import SwiftUI

/// A Liquid Glass button style for capsule and circle buttons.
///
/// Use it through ``SwiftUI/ButtonStyle/capsule`` and ``SwiftUI/ButtonStyle/circle``.
/// The height follows `controlSize`, the destructive role turns the button red,
/// and a disabled button fades. Pair it with ``SwiftUICore/View/buttonLoading(_:)``
/// to show a spinner while an action runs.
public struct ActionButtonStyle: ButtonStyle {
    /// What fills the button.
    public enum Fill: Sendable {
        /// Liquid Glass with primary text, or red text for the destructive role.
        case glass
        /// Black in light mode and white in dark mode.
        case contrast
        /// The tint color with white text, or red for the destructive role.
        case tint
    }

    var fill: Fill = .glass
    var isCircle = false

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.controlSize) private var controlSize
    @Environment(\.isButtonLoading) private var isLoading

    public func makeBody(configuration: Configuration) -> some View {
        let foreground = foreground(for: configuration.role)

        label(configuration)
            .font(font)
            .foregroundStyle(foreground)
            .opacity(isLoading ? 0 : 1)
            .overlay {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(foreground)
                        .environment(\.colorScheme, spinnerScheme)
                }
            }
            .background(background(for: configuration.role), in: shape)
            .brightness(configuration.isPressed ? -0.08 : 0)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
            .contentShape(.interaction, shape)
            .opacity(isEnabled || isLoading ? 1 : 0.5)
            .glassEffect(.regular.interactive(isEnabled), in: shape)
    }

    @ViewBuilder
    private func label(_ configuration: Configuration) -> some View {
        if isCircle {
            configuration.label
                .labelStyle(.iconOnly)
                .frame(width: metrics.height, height: metrics.height)
        } else {
            configuration.label
                .padding(.horizontal, metrics.horizontal)
                .padding(.vertical, 4)
                .frame(minHeight: metrics.height)
        }
    }

    private var shape: AnyShape {
        isCircle ? AnyShape(.circle) : AnyShape(.capsule)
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

    private var spinnerScheme: ColorScheme {
        switch fill {
        case .glass: colorScheme
        case .contrast: colorScheme == .dark ? .light : .dark
        case .tint: .dark
        }
    }

    private func foreground(for role: ButtonRole?) -> Color {
        switch fill {
        case .glass: role == .destructive ? .red : .primary
        case .contrast: colorScheme == .dark ? .black : .white
        case .tint: .white
        }
    }

    private func background(for role: ButtonRole?) -> AnyShapeStyle {
        switch fill {
        case .glass: AnyShapeStyle(.clear)
        case .contrast: AnyShapeStyle(colorScheme == .dark ? Color.white : Color.black)
        case .tint: role == .destructive ? AnyShapeStyle(.red) : AnyShapeStyle(.tint)
        }
    }
}

extension ButtonStyle where Self == ActionButtonStyle {
    /// A Liquid Glass capsule button.
    ///
    /// ```swift
    /// Button("Calendar", systemImage: "calendar") { }
    ///     .buttonStyle(.capsule)
    /// ```
    public static var capsule: ActionButtonStyle {
        ActionButtonStyle()
    }

    /// A capsule button with the given fill.
    public static func capsule(_ fill: ActionButtonStyle.Fill) -> ActionButtonStyle {
        ActionButtonStyle(fill: fill)
    }

    /// A Liquid Glass circle button that shows only the icon.
    ///
    /// Give the button a title anyway: VoiceOver reads it.
    public static var circle: ActionButtonStyle {
        ActionButtonStyle(isCircle: true)
    }

    /// A circle button with the given fill.
    public static func circle(_ fill: ActionButtonStyle.Fill) -> ActionButtonStyle {
        ActionButtonStyle(fill: fill, isCircle: true)
    }
}

extension EnvironmentValues {
    @Entry var isButtonLoading = false
}

extension View {
    /// Shows a spinner in place of the title of capsule and circle buttons, and disables them while it's `true`.
    ///
    /// ```swift
    /// Button("Save") { Task { await save() } }
    ///     .buttonStyle(.capsule(.contrast))
    ///     .buttonLoading(isSaving)
    /// ```
    public func buttonLoading(_ isLoading: Bool) -> some View {
        environment(\.isButtonLoading, isLoading)
            .disabled(isLoading)
    }
}

#Preview {
    VStack(spacing: 16) {
        HStack(spacing: 8) {
            Button("Calendar") {}
                .buttonStyle(.capsule)
            Button("New campaign", systemImage: "plus") {}
                .buttonStyle(.capsule(.contrast))
            Button("Saving", systemImage: "checkmark") {}
                .buttonStyle(.capsule(.contrast))
                .buttonLoading(true)
        }

        HStack(spacing: 8) {
            Button("Loading") {}
                .buttonStyle(.capsule)
            Button("Delete", systemImage: "trash", role: .destructive) {}
                .buttonStyle(.capsule(.tint))
        }
        .buttonLoading(true)

        HStack(spacing: 8) {
            Button("Small") {}
                .controlSize(.small)
            Button("Regular") {}
        }
        .buttonStyle(.capsule)

        HStack(spacing: 8) {
            Button("Back", systemImage: "chevron.left") {}
                .buttonStyle(.circle)
            Button("Add", systemImage: "plus") {}
                .buttonStyle(.circle(.contrast))
            Button("Delete", systemImage: "trash", role: .destructive) {}
                .buttonStyle(.circle(.tint))
        }

        Button("Delete promotion", systemImage: "trash", role: .destructive) {}
            .buttonStyle(.capsule(.tint))

        HStack(spacing: 10) {
            Button {} label: {
                Label("Email", systemImage: "envelope.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(.blue)

            Button {} label: {
                Label("WhatsApp", systemImage: "message.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(.green)
        }
        .buttonStyle(.capsule(.tint))
        .frame(width: 340)

        Button("Disabled") {}
            .buttonStyle(.capsule)
            .disabled(true)
    }
    .padding()
}
