import SwiftUI

@Observable
@MainActor
public final class Toast {
    public static let shared = Toast()

    fileprivate var items: [ToastItem] = []

    private init() {}

    public func present(
        _ title: String,
        systemImage: String? = nil,
        tint: Color = .primary,
        isDismissible: Bool = false,
        duration: Duration = .seconds(1.5)
    ) {
        withAnimation(.snappy) {
            items.append(ToastItem(title: title, systemImage: systemImage, tint: tint, isDismissible: isDismissible, duration: duration))
        }
    }

    fileprivate func dismiss(_ item: ToastItem) {
        withAnimation(.snappy) {
            items.removeAll { $0.id == item.id }
        }
    }
}

extension View {
    public func toastHost() -> some View {
        modifier(ToastHost())
    }
}

private struct ToastItem: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String?
    let tint: Color
    let isDismissible: Bool
    let duration: Duration
}

#if os(iOS)
private struct ToastHost: ViewModifier {
    @State private var overlayWindow: UIWindow?

    func body(content: Content) -> some View {
        content
            .onAppear {
                guard overlayWindow == nil, let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
                let window = PassthroughWindow(windowScene: windowScene)
                window.backgroundColor = .clear
                let rootController = UIHostingController(rootView: ToastStack())
                rootController.view.frame = windowScene.keyWindow?.frame ?? .zero
                rootController.view.backgroundColor = .clear
                window.rootViewController = rootController
                window.isHidden = false
                overlayWindow = window
            }
    }
}

private final class PassthroughWindow: UIWindow {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let view = super.hitTest(point, with: event) else { return nil }
        return rootViewController?.view == view ? nil : view
    }
}
#else
private struct ToastHost: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay {
                ToastStack()
            }
    }
}
#endif

private struct ToastStack: View {
    private let model = Toast.shared

    var body: some View {
        ZStack {
            ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                let depth = CGFloat(min(model.items.count - 1 - index, 2))
                ToastView(item: item)
                    .scaleEffect(1 - depth * 0.1)
                    .offset(y: depth * -10)
                    .zIndex(Double(index))
            }
        }
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

private struct ToastView: View {
    let item: ToastItem

    var body: some View {
        HStack(spacing: 10) {
            if let systemImage = item.systemImage {
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(item.tint)
            }
            Text(item.title)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .contentShape(.capsule)
        .glassEffect(.regular, in: .capsule)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onEnded { value in
                    guard item.isDismissible, value.translation.height + value.velocity.height > 100 else { return }
                    Toast.shared.dismiss(item)
                }
        )
        .task {
            guard (try? await Task.sleep(for: item.duration)) != nil else { return }
            Toast.shared.dismiss(item)
        }
        .padding(.horizontal, 40)
        .transition(.offset(y: 150))
    }
}

#Preview {
    Button("Show Toast") {
        Toast.shared.present("Saved", systemImage: "checkmark.circle.fill", tint: .green)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .toastHost()
}
