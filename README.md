# DesignKit

Reusable SwiftUI components built on Liquid Glass for iOS 26 and macOS 26: buttons, cards and a chip picker. Each component follows the way SwiftUI's own controls work — button styles, `@ViewBuilder` content, bindings, `controlSize`, `tint` and `role` — so it reads like native code and adapts to the platform.

![DesignKit overview](Assets/overview.png)

## Requirements

- iOS 26 / macOS 26
- Swift 6.2, Xcode 26

## Installation

**Xcode:** File → Add Package Dependencies… → paste the URL below → add the `DesignKit` library to your app targets.

```
https://github.com/BenjiLoyaApple/DesignKit
```

**Package.swift:**

```swift
dependencies: [
    .package(url: "https://github.com/BenjiLoyaApple/DesignKit", from: "0.1.0")
],
targets: [
    .target(name: "MyApp", dependencies: ["DesignKit"])
]
```

Then import it where you use the components:

```swift
import DesignKit
```

## Buttons

![Buttons](Assets/buttons.png)

A button style for capsule and circle buttons. Use it with a regular `Button`, so title, icon, action, `role`, `disabled` and keyboard shortcuts work as usual.

```swift
Button("Calendar") { }
    .buttonStyle(.capsule)                          // glass

Button("New campaign", systemImage: "plus") { }
    .buttonStyle(.capsule(.contrast))               // black in light mode, white in dark mode

Button("Delete", systemImage: "trash", role: .destructive) { }
    .buttonStyle(.capsule(.tint))                   // red for the destructive role

Button("WhatsApp", systemImage: "message.fill") { }
    .buttonStyle(.capsule(.tint))
    .tint(.green)                                   // any color through tint

Button("Back", systemImage: "chevron.left") { }
    .buttonStyle(.circle)                           // icon only, the title stays for VoiceOver
```

| Option | How |
| --- | --- |
| Fill | `.glass` (default), `.contrast`, `.tint` |
| Shape | `.capsule`, `.circle` |
| Color | `.tint(...)` for the `.tint` fill; `role: .destructive` turns it red |
| Size | `.controlSize(.small)` — 28 pt, default — 36 pt |
| Loading | `.buttonLoading(isSaving)` — shows a spinner inside and disables the button |
| Full width | put `.frame(maxWidth: .infinity)` on the label |

```swift
Button { save() } label: {
    Label("Save", systemImage: "checkmark")
        .frame(maxWidth: .infinity)
}
.buttonStyle(.capsule(.contrast))
.buttonLoading(viewModel.isSaving)
```

A style set on a container applies to every button inside it:

```swift
HStack {
    Button("Cancel") { }
    Button("Save") { }
}
.buttonStyle(.capsule)
```

## Cards

![Cards](Assets/cards.png)

`Card` is a container with optional header, padding and a glass or outlined surface. It stretches to the available width.

```swift
Card("Contacts") {
    Label("hello@example.com", systemImage: "envelope")
    Label("+1 (212) 555-0100", systemImage: "phone")
}

Card(.outlined) {
    Text("$42,000")
        .font(.largeTitle)
} header: {
    Label("Revenue", systemImage: "chart.bar")
    Spacer()
    Text("+12%")
}

Card(cornerRadius: 24, padding: 20, spacing: 8) {
    Text("Custom radius, padding and spacing")
}
```

| Parameter | Default |
| --- | --- |
| style | `.glass`, or `.outlined` |
| `cornerRadius` | 16 |
| `padding` | 16 |
| `spacing` | 12 — between header and content items |

For content that goes edge to edge, such as a photo, use the surface alone:

```swift
AsyncImage(url: url)
    .frame(height: 180)
    .card(cornerRadius: 20)          // or .card(.outlined, cornerRadius: 20)
```

### Pressable

`.pressable` makes any view a button that shrinks when pressed and, on macOS, grows slightly on hover. Handy for tappable cards:

```swift
Button { open(car) } label: {
    CarCard(car: car)
}
.buttonStyle(.pressable)
```

## Chip picker

![Chip picker](Assets/chips.png)

`ChipPicker` picks one option from a horizontal, scrollable row of chips. The selection slides between chips, the row scrolls to the selected chip, and on iOS a selection haptic plays.

```swift
ChipPicker(Category.allCases, selection: $category) { category in
    Text(category.title)
}

ChipPicker([nil] + Category.allCases.map(Optional.some), selection: $category, style: .plain) { category in
    Text(category?.title ?? "All")
}
.controlSize(.small)
.contentMargins(.horizontal, 16, for: .scrollContent)
```

| Option | How |
| --- | --- |
| Style | `.glass` (default) — glass chips; `.plain` — only the selected chip is filled |
| Options | any `Hashable` values, including an optional for "All" |
| Size | `.controlSize(.small)` — 28 pt, default — 36 pt |
| Edges | `.contentMargins(.horizontal, ..., for: .scrollContent)` |
| Disabled | `.disabled(true)` |

## Previews

Every component file has an Xcode Preview. Open `Package.swift` in Xcode and use the canvas to try the components without an app.

## License

DesignKit is available under the MIT license. See [LICENSE](LICENSE).
