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

    func makeNSView(context: Context) -> DotLottiePlayerUIView {
        let config = AnimationConfig(autoplay: false, loop: false)
        let view = DotLottiePlayerUIView(name: fileName, bundle: .main, config: config) { playerView, error in
            if let error {
                print("[HouraLottie] failed to load \(fileName): \(error.localizedDescription)")
                return
            }
            _ = playerView.setProgress(0)
            _ = playerView.play()
        }
        view.loopMode = .playOnce
        view.animationSpeed = 1.0
        return view
    }

    func updateNSView(_ nsView: DotLottiePlayerUIView, context: Context) {}
}
