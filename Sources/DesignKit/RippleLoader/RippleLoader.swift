#if os(iOS)
import SwiftUI
import UIKit

// MARK: -  Phase
/// The stage of the save overlay shown by ``SwiftUICore/View/rippleLoader(phase:)``.
public enum RippleLoaderPhase: Sendable {
    /// A spinning medallion while the save runs.
    case loading
    /// A check mark and a ripple wave across the screen.
    case success
}

// MARK: -  Timing
private enum RippleLoaderTiming {
    static let loadingRampDuration: TimeInterval = 1.0
    static let successDuration: TimeInterval = 0.82 * 1.5
    static let successShrinkDuration: TimeInterval = 0.12
    static let overlayFadeDuration: TimeInterval = 0.28
}

// MARK: -  Wave Style
private enum RippleLoaderWaveStyle {
    struct Ring: Identifiable {
        let id: String
        let opacityMultiplier: CGFloat
        let lineWidth: CGFloat
        let blurRadius: CGFloat
    }

    static let originDiameterScale: CGFloat = 0.75 * 1.215
    static let minimumStartScale: CGFloat = 0.08
    static let baseStrokeOpacity: CGFloat = 0.30
    static let strokeOpacityFade: CGFloat = 0.24
    static let veilMaximumOpacity: CGFloat = 0.22
    static let veilProgressMultiplier: CGFloat = 0.18

    static let shaderAmplitude: Float = 24
    static let shaderBandWidth: Float = 44
    static let shaderCycles: Float = 6
    static let maxSampleOffset = CGSize(width: 64, height: 64)

    static let rings: [Ring] = [
        Ring(id: "core", opacityMultiplier: 1, lineWidth: 1.9, blurRadius: 4.5),
        Ring(id: "glow", opacityMultiplier: 0.45, lineWidth: 4.5, blurRadius: 12)
    ]
}

private struct RippleLoaderScene {
    let center: CGPoint
    let farthestDistance: CGFloat
    let isSuccess: Bool
    let waveProgress: CGFloat
    let waveDiameter: CGFloat
    let waveOriginDiameter: CGFloat
    let waveScale: CGFloat
    let waveStrokeOpacity: CGFloat
    let veilOpacity: CGFloat

    init(size: CGSize, phase: RippleLoaderPhase, elapsed: TimeInterval, loaderSize: CGFloat) {
        center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        farthestDistance = hypot(size.width * 0.5, size.height * 0.5)
        isSuccess = phase == .success
        waveProgress = isSuccess ? CGFloat(min(max(elapsed / RippleLoaderTiming.successDuration, 0), 1)) : 0

        waveDiameter = farthestDistance * 2.0
        waveOriginDiameter = loaderSize * RippleLoaderWaveStyle.originDiameterScale

        let waveStartScale = max(
            waveOriginDiameter / max(waveDiameter, 1),
            RippleLoaderWaveStyle.minimumStartScale
        )
        waveScale = waveStartScale + ((1.0 - waveStartScale) * waveProgress)
        waveStrokeOpacity = max(
            0,
            isSuccess ? RippleLoaderWaveStyle.baseStrokeOpacity - (waveProgress * RippleLoaderWaveStyle.strokeOpacityFade) : 0
        )
        veilOpacity = isSuccess
            ? min(RippleLoaderWaveStyle.veilMaximumOpacity, waveProgress * RippleLoaderWaveStyle.veilProgressMultiplier)
            : 0
    }
}

// MARK: - Portal
@MainActor
private final class RippleLoaderPortal {
    static let shared = RippleLoaderPortal()

    private var activeOwnerID: UUID?
    private var overlayWindow: UIWindow?
    private var overlayController: UIHostingController<RippleLoaderHostView>?
    private var snapshotImage: UIImage?

    func syncPresentation(
        phase: RippleLoaderPhase?,
        ownerID: UUID,
        loaderSize: CGFloat
    ) {
        guard let phase else {
            clearPresentation(ownerID: ownerID)
            return
        }

        if phase == .loading || snapshotImage == nil {
            snapshotImage = captureKeyWindowSnapshot()
        }

        guard let windowScene = presentationWindowScene() else { return }

        activeOwnerID = ownerID
        installOverlayWindowIfNeeded(in: windowScene)
        overlayController?.rootView = RippleLoaderHostView(
            phase: phase,
            loaderSize: loaderSize,
            snapshotImage: snapshotImage
        )
        overlayWindow?.isHidden = false
    }

    func clearPresentation(ownerID: UUID) {
        guard activeOwnerID == ownerID else { return }
        activeOwnerID = nil
        snapshotImage = nil
        let window = overlayWindow
        UIView.animate(
            withDuration: RippleLoaderTiming.overlayFadeDuration,
            delay: 0,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            window?.alpha = 0
        } completion: { _ in
            self.overlayController?.rootView = RippleLoaderHostView()
            window?.isHidden = true
            window?.alpha = 1
        }
    }

    private func captureKeyWindowSnapshot() -> UIImage? {
        guard let window = presentationWindowScene()?.keyWindow else { return nil }

        let renderer = UIGraphicsImageRenderer(bounds: window.bounds)
        return renderer.image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
        }
    }

    private func installOverlayWindowIfNeeded(in windowScene: UIWindowScene) {
        guard overlayWindow == nil else { return }

        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .clear
        window.windowLevel = .alert + 1

        let containerController = RippleLoaderContainerController()
        window.rootViewController = containerController
        window.isHidden = true

        overlayController = containerController.hostingController
        overlayWindow = window
    }

    private func presentationWindowScene() -> UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first(where: { scene in
                scene.activationState == .foregroundActive &&
                scene.keyWindow != nil
            })
    }
}

private final class RippleLoaderContainerController: UIViewController {
    let hostingController = UIHostingController(rootView: RippleLoaderHostView())

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.backgroundColor = .clear
        view.addSubview(hostingController.view)

        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        hostingController.didMove(toParent: self)
    }
}

// MARK: -  Overlay
private struct RippleLoaderOverlay<Content: View>: View {
    var phase: RippleLoaderPhase = .loading
    var loaderSize: CGFloat = 72
    @ViewBuilder var content: () -> Content

    @State private var phaseStartedAt = Date.now

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let elapsed = timeline.date.timeIntervalSince(phaseStartedAt)
                let scene = RippleLoaderScene(
                    size: proxy.size,
                    phase: phase,
                    elapsed: elapsed,
                    loaderSize: loaderSize
                )

                ZStack {
                    rippleSurface(for: scene)

                    if scene.isSuccess {
                        ForEach(RippleLoaderWaveStyle.rings) { ring in
                            rippleRing(
                                style: ring,
                                scene: scene
                            )
                        }
                    }

                    RippleLoaderMedallion(
                        phase: phase,
                        size: loaderSize,
                        phaseElapsed: elapsed
                    )
                    .position(scene.center)
                }
            }
        }
        .onChange(of: phase, initial: true) {
            phaseStartedAt = .now
        }
    }

    @ViewBuilder
    private func rippleSurface(for scene: RippleLoaderScene) -> some View {
        if scene.isSuccess {
            content()
                .compositingGroup()
                .distortionEffect(
                    ShaderLibrary.bundle(.module).designKitRippleLoader(
                        .float2(Float(scene.center.x), Float(scene.center.y)),
                        .float(Float(scene.waveProgress)),
                        .float(RippleLoaderWaveStyle.shaderAmplitude),
                        .float(Float(scene.waveOriginDiameter * 0.5)),
                        .float(Float(scene.farthestDistance + loaderSize)),
                        .float(RippleLoaderWaveStyle.shaderBandWidth),
                        .float(RippleLoaderWaveStyle.shaderCycles)
                    ),
                    maxSampleOffset: RippleLoaderWaveStyle.maxSampleOffset
                )
                .overlay {
                    Rectangle()
                        .fill(Color.white.opacity(scene.veilOpacity))
                }
        } else {
            content()
        }
    }

    private func rippleRing(
        style: RippleLoaderWaveStyle.Ring,
        scene: RippleLoaderScene
    ) -> some View {
        Circle()
            .stroke(
                Color.white.opacity(scene.waveStrokeOpacity * style.opacityMultiplier),
                lineWidth: style.lineWidth
            )
            .frame(width: scene.waveDiameter, height: scene.waveDiameter)
            .scaleEffect(scene.waveScale)
            .blur(radius: style.blurRadius)
            .blendMode(.screen)
            .position(scene.center)
    }
}

private struct RippleLoaderHostView: View {
    var phase: RippleLoaderPhase?
    var loaderSize: CGFloat = 72
    var snapshotImage: UIImage?

    var body: some View {
        if let phase {
            RippleLoaderOverlay(
                phase: phase,
                loaderSize: loaderSize
            ) {
                overlayContent(for: phase)
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private func overlayContent(for phase: RippleLoaderPhase) -> some View {
        if phase == .success {
            if let snapshotImage {
                Image(uiImage: snapshotImage)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else {
                Color(uiColor: .systemBackground)
                    .ignoresSafeArea()
            }
        } else {
            Color.clear
                .ignoresSafeArea()
        }
    }
}

// MARK: -  Presenter
private struct RippleLoaderPresenterModifier: ViewModifier {
    let phase: RippleLoaderPhase?
    let loaderSize: CGFloat

    private let portal = RippleLoaderPortal.shared
    @State private var ownerID = UUID()

    func body(content: Content) -> some View {
        content
            .onChange(of: phase, initial: true) { _, newValue in
                syncPresentation(for: newValue)
            }
            .onDisappear {
                portal.clearPresentation(ownerID: ownerID)
            }
    }

    private func syncPresentation(for phase: RippleLoaderPhase?) {
        portal.syncPresentation(
            phase: phase,
            ownerID: ownerID,
            loaderSize: loaderSize
        )
    }
}

// MARK: -  View Modifier
extension View {
    /// Covers the whole screen, sheets included, with a save overlay while `phase` isn't `nil`.
    ///
    /// Available on iOS. Drive it with ``RippleLoaderFlow/run(phase:successHold:action:)``.
    ///
    /// - Parameter phase: The stage to show, or `nil` to hide the overlay.
    public func rippleLoader(phase: RippleLoaderPhase?) -> some View {
        modifier(RippleLoaderPresenterModifier(phase: phase, loaderSize: 72))
    }
}

// MARK: -  Flow
@MainActor
/// Runs an async action with the save overlay shown by ``SwiftUICore/View/rippleLoader(phase:)``.
public enum RippleLoaderFlow {
    /// Hides the keyboard, shows loading, runs the action, and shows success if it returns `true`.
    ///
    /// It returns after the success animation has finished, so you can dismiss the screen right away.
    ///
    /// ```swift
    /// let didSave = await RippleLoaderFlow.run(phase: $savePhase) {
    ///     await viewModel.save()
    /// }
    /// if didSave { dismiss() }
    /// ```
    ///
    /// - Parameters:
    ///   - phase: The binding passed to ``SwiftUICore/View/rippleLoader(phase:)``.
    ///   - successHold: How long the success state stays before the overlay fades.
    ///   - action: The work to run. Return `true` when it succeeded.
    /// - Returns: The action's result.
    public static func run(
        phase: Binding<RippleLoaderPhase?>,
        successHold: Duration = .seconds(1.15),
        action: @escaping @MainActor () async -> Bool
    ) async -> Bool {
        dismissKeyboard()
        phase.wrappedValue = .loading

        guard await action() else {
            phase.wrappedValue = nil
            return false
        }

        phase.wrappedValue = .success
        try? await Task.sleep(for: successHold)

        phase.wrappedValue = nil
        try? await Task.sleep(for: .milliseconds(Int(RippleLoaderTiming.overlayFadeDuration * 1000) + 40))
        return true
    }

    private static func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

// MARK: -  Medallion Style
private enum RippleLoaderMedallionStyle {
    static let diskScale: CGFloat = 0.585
    static let symbolFontScale: CGFloat = 0.56

    static let loadingSymbol = "arrow.triangle.2.circlepath"
    static let successSymbol = "checkmark"

    static let restingScale: CGFloat = 1.0
    static let loadingTargetScale: CGFloat = 1.7

    static let loadingRampBaseAngle: Double = 28
    static let loadingRampSpinAngle: Double = 640
    static let loadingTerminalVelocity: Double = 760
    static let successUnwindAngle: Double = 72

    static func diskSize(for size: CGFloat) -> CGFloat {
        size * diskScale
    }

    static func symbol(for phase: RippleLoaderPhase) -> String {
        phase == .loading ? loadingSymbol : successSymbol
    }

    static func scale(for phase: RippleLoaderPhase, elapsed: TimeInterval) -> CGFloat {
        switch phase {
        case .loading:
            let progress = normalized(elapsed / RippleLoaderTiming.loadingRampDuration)
            let eased = easeOut(progress, power: 2.15)
            return lerp(from: restingScale, to: loadingTargetScale, progress: eased)

        case .success:
            let progress = normalized(elapsed / RippleLoaderTiming.successShrinkDuration)
            let eased = easeOut(progress, power: 3)
            return lerp(from: loadingTargetScale, to: restingScale, progress: eased)
        }
    }

    static func rotation(for phase: RippleLoaderPhase, elapsed: TimeInterval) -> Double {
        switch phase {
        case .loading:
            let clampedTime = min(max(elapsed, 0), RippleLoaderTiming.loadingRampDuration)
            let rampProgress = clampedTime / RippleLoaderTiming.loadingRampDuration
            let easedProgress = pow(rampProgress, 1.9)
            let rampAngle = (loadingRampBaseAngle * rampProgress) + (loadingRampSpinAngle * easedProgress)
            let terminalTime = max(0, elapsed - RippleLoaderTiming.loadingRampDuration)
            return rampAngle + (loadingTerminalVelocity * terminalTime)

        case .success:
            let progress = normalized(elapsed / RippleLoaderTiming.successShrinkDuration)
            let eased = 1 - pow(1 - progress, 3)
            return successUnwindAngle * (1 - eased)
        }
    }

    private static func normalized(_ value: Double) -> CGFloat {
        CGFloat(min(max(value, 0), 1))
    }

    private static func lerp(from: CGFloat, to: CGFloat, progress: CGFloat) -> CGFloat {
        from + ((to - from) * progress)
    }

    private static func easeOut(_ value: CGFloat, power: CGFloat) -> CGFloat {
        1 - pow(1 - value, power)
    }
}

// MARK: -  Medallion
private struct RippleLoaderMedallion: View {
    let phase: RippleLoaderPhase
    let size: CGFloat
    let phaseElapsed: TimeInterval

    private var diskSize: CGFloat {
        RippleLoaderMedallionStyle.diskSize(for: size)
    }

    private var medallionScale: CGFloat {
        RippleLoaderMedallionStyle.scale(for: phase, elapsed: phaseElapsed)
    }

    private var rotationAngle: Double {
        RippleLoaderMedallionStyle.rotation(for: phase, elapsed: phaseElapsed)
    }

    private var symbol: String {
        RippleLoaderMedallionStyle.symbol(for: phase)
    }
    
    var body: some View {
        Circle()
            .fill(.black)
            .frame(width: diskSize, height: diskSize)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: diskSize * RippleLoaderMedallionStyle.symbolFontScale, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(
                        .symbolEffect(
                            .replace.downUp.wholeSymbol
                        )
                    )
                    .rotationEffect(.degrees(rotationAngle))
            }
            .shadow(color: .black.opacity(0.33), radius: 16, x: 4, y: 4)
            .scaleEffect(medallionScale)
            .frame(width: size, height: size)
    }
}

#Preview {
    @Previewable @State var phase: RippleLoaderPhase?

    Button("Save") {
        Task {
            _ = await RippleLoaderFlow.run(phase: $phase) {
                try? await Task.sleep(for: .seconds(1.5))
                return true
            }
        }
    }
    .buttonStyle(.capsule(.contrast))
    .rippleLoader(phase: phase)
}
#endif
