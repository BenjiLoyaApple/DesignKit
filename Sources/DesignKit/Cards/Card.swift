import SwiftUI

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
