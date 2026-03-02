import AppKit
import DotLottie
import SwiftUI

struct LottieAnimationView: View {
    let kind: FinishedAnimationKind

    var body: some View {
        DotLottieOneShotView(fileName: kind.resourceName)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityHidden(true)
    }
}

private struct DotLottieOneShotView: NSViewRepresentable {
    let fileName: String

    func makeNSView(context: Context) -> DotLottieHostView {
        DotLottieHostView(fileName: fileName)
    }

    func updateNSView(_ nsView: DotLottieHostView, context: Context) {}
}

private final class DotLottieHostView: NSView {
    private let playerView: DotLottiePlayerUIView
    private var didStartPlayback = false
    private var lastResizeWidth = 0
    private var lastResizeHeight = 0

    init(fileName: String) {
        let config = AnimationConfig(autoplay: false, loop: false)
        playerView = DotLottiePlayerUIView(name: fileName, bundle: .main, config: config)
        super.init(frame: .zero)

        wantsLayer = true
        layer?.masksToBounds = true

        playerView.loopMode = .playOnce
        playerView.animationSpeed = 1.0

        addSubview(playerView)
        playerView.frame = bounds
        playerView.autoresizingMask = [.width, .height]

        playerView.animationLoaded = { [weak self] _, animation in
            guard let self else { return }
            if animation == nil {
                print("[HouraLottie] failed to load animation")
                return
            }
            self.resizeAnimationToFitBounds()
            self.playOneShotIfNeeded()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {
        super.layout()
        playerView.frame = bounds
        resizeAnimationToFitBounds()
    }

    private func playOneShotIfNeeded() {
        guard !didStartPlayback else { return }
        didStartPlayback = true
        _ = playerView.setProgress(0)
        _ = playerView.play()
    }

    private func resizeAnimationToFitBounds() {
        guard bounds.width > 1, bounds.height > 1 else { return }
        guard let animation = playerView.dotLottieAnimation else { return }

        let scale = window?.backingScaleFactor
            ?? NSScreen.main?.backingScaleFactor
            ?? 2.0

        let width = max(Int(bounds.width * scale), 1)
        let height = max(Int(bounds.height * scale), 1)
        guard width != lastResizeWidth || height != lastResizeHeight else { return }

        lastResizeWidth = width
        lastResizeHeight = height
        animation.resize(width: width, height: height)
    }
}
