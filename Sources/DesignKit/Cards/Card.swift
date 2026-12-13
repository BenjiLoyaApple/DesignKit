import SwiftUI

/// A container that groups related content on a glass or outlined surface, with an optional header.
///
/// ```swift
/// Card("Contacts") {
///     Text(email)
///     Text(phone)
/// }
/// ```
public struct Card<Header: View, Content: View>: View {
    private let style: CardStyle
    private let cornerRadius: CGFloat
    private let padding: CGFloat
    private let spacing: CGFloat
    private let hasHeader: Bool
    private let header: Header
    private let content: Content

    public init(
        _ style: CardStyle = .glass,
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        spacing: CGFloat = 12,
        /// Creates a card with a custom header, such as a title with a button.
        ///
        /// - Parameters:
        ///   - style: The card's surface.
        ///   - cornerRadius: The radius of the corners.
        ///   - padding: The space around the content.
        ///   - spacing: The space between the header and the content.
        ///   - content: The card's content.
        ///   - header: The views shown in one line at the top, in the headline font.
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header
    ) {
        self.style = style
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.spacing = spacing
        self.hasHeader = true
        self.header = header()
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            if hasHeader {
                HStack(alignment: .firstTextBaseline) {
                    header
                }
                .font(.headline)
                .lineLimit(1)
            }
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(style, cornerRadius: cornerRadius)
    }
}

extension Card where Header == EmptyView {
    /// Creates a card without a header.
    ///
    /// - Parameters:
    ///   - style: The card's surface.
    ///   - cornerRadius: The radius of the corners.
    ///   - padding: The space around the content.
    ///   - spacing: The space between the content's views.
    ///   - content: The card's content.
    public init(
        _ style: CardStyle = .glass,
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        spacing: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self.style = style
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.spacing = spacing
        self.hasHeader = false
        self.header = EmptyView()
        self.content = content()
    }
}

extension Card where Header == Text {
    public init(
        /// Creates a card with a title.
        ///
        /// - Parameters:
        ///   - title: The title's key in your string catalog.
        ///   - style: The card's surface.
        ///   - cornerRadius: The radius of the corners.
        ///   - padding: The space around the content.
        ///   - spacing: The space between the title and the content.
        ///   - content: The card's content.
        _ title: LocalizedStringKey,
        style: CardStyle = .glass,
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        spacing: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self.init(style, cornerRadius: cornerRadius, padding: padding, spacing: spacing, content: content) {
            Text(title)
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            Card("Contacts") {
                Text("email@example.com")
                Text("+1 (223) 123-4567")
            }

            Card(.outlined) {
                Text("Line chart")
                    .frame(height: 80)
            } header: {
                Label("Daily revenue", systemImage: "chart.bar")
                Spacer()
                Text(verbatim: "$42,000")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Card(cornerRadius: 24, padding: 20) {
                Text("No header, custom radius and padding")
            }
        }
        .padding()
    }
}
