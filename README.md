# DesignKit

[![Build](https://github.com/BenjiLoyaApple/DesignKit/actions/workflows/build.yml/badge.svg)](https://github.com/BenjiLoyaApple/DesignKit/actions/workflows/build.yml)

Reusable SwiftUI components built on Liquid Glass for iOS 26 and macOS 26: buttons, cards, a chip picker, badges, loading placeholders, toasts, animated numbers, gold foil text and a save overlay. Each component follows the way SwiftUI's own controls work — button styles, `@ViewBuilder` content, bindings, `controlSize`, `tint` and `role` — so it reads like native code and adapts to the platform.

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
    .package(url: "https://github.com/BenjiLoyaApple/DesignKit", from: "0.3.1")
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

## Badges

![Badges](Assets/badges.png)

`Badge` is a small capsule label for a status, a category or a spec.

```swift
Badge("Confirmed")
    .tint(.purple)                                  // tinted: colored text on a light tint

Badge("620 hp", systemImage: "bolt.fill", style: .neutral)

Badge("Luxury", systemImage: "star.fill", style: .neutral)
    .foregroundStyle(.orange)
    .font(.caption2.weight(.semibold))
    .tracking(1.5)
```

| Option | How |
| --- | --- |
| Style | `.tinted` (default) — color from `.tint(...)`; `.neutral` — gray capsule, text from `.foregroundStyle(...)` |
| Icon | `systemImage:` |
| Size | `.controlSize(.small)`, default, `.controlSize(.large)` |
| Font | its own per size; `.font(...)` on the badge or its container replaces it |

## Loading placeholders

![Skeleton](Assets/loading.png)

`.skeleton(isRedacted:)` turns real content into gray placeholders with a light sweep while data loads. Show the screen with sample data and switch it off when the real data arrives:

```swift
Card("Revenue") {
    Text(revenue.formatted(.currency(code: "USD")))
}
.skeleton(isRedacted: isLoading)
```

`.shimmer()` adds a moving highlight to placeholder shapes you draw yourself, such as a list row skeleton:

```swift
HStack {
    Circle()
        .frame(width: 44, height: 44)
    RoundedRectangle(cornerRadius: 3)
        .frame(width: 120, height: 13)
}
.foregroundStyle(.primary.opacity(0.05))
.shimmer()
```

## Toast

![Toast](Assets/toast.png)

A short message at the bottom of the screen that hides itself. Add the host once at the root of the app, then present from anywhere on the main actor. On iOS toasts show above sheets and full-screen covers.

```swift
WindowGroup {
    ContentView()
        .toastHost()
}

Toast.shared.present("Booking saved", systemImage: "checkmark.circle.fill", tint: .green)

Toast.shared.present("No connection", systemImage: "wifi.slash", tint: .red, isDismissible: true, duration: .seconds(3))
```

`isDismissible` lets people swipe the toast down; the default duration is 1.5 seconds.

## Animated number

`AnimatedNumberText` rolls a number to its new value with the system numeric text transition. It counts up when it first appears and waits until it scrolls into view if you ask it to.

```swift
AnimatedNumberText(value: balance, format: { $0.formatted(.currency(code: "USD")) })
    .font(.largeTitle.bold())

AnimatedNumberText(value: bookings, format: { "\($0)" }, waitsForScrollVisibility: true)
```

It doesn't animate while Reduce Motion is on or the view is redacted.

## Gold text

![Gold text](Assets/gold.png)

`GoldText` fills text with animated gold foil and a slow light sweep, drawn by a Metal shader. Set the font as usual:

```swift
GoldText("360 Luxury")
    .font(.system(size: 54, weight: .bold, design: .serif))

GoldText(car.brand)
    .font(.custom("Didot", size: 33))
```

## Save overlay (iOS)

`.rippleLoader(phase:)` covers the whole screen, sheets included, while a save runs: a spinning medallion while loading, then a check mark and a ripple wave across the screen on success. `RippleLoaderFlow.run` drives it around your async action — it hides the keyboard, shows loading, runs the action, and shows success only when the action returns `true`:

```swift
@State private var savePhase: RippleLoaderPhase?

Form { ... }
    .rippleLoader(phase: savePhase)

Button("Save") {
    Task {
        let didSave = await RippleLoaderFlow.run(phase: $savePhase) {
            await viewModel.save()
        }
        if didSave { dismiss() }
    }
}
```

`run` returns after the success animation has finished, so dismissing the screen right after it looks smooth.

The save overlay is available on iOS only: it draws over sheets through its own window, which macOS apps don't need. On macOS, use `.buttonLoading(_:)` on the save button instead.

## Previews

Every component file has an Xcode Preview. Open `Package.swift` in Xcode and use the canvas to try the components without an app.

## License

DesignKit is available under the MIT license. See [LICENSE](LICENSE).
