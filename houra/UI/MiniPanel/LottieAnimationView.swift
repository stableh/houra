import DotLottie
import SwiftUI

struct LottieAnimationView: View {
    let kind: FinishedAnimationKind

    var body: some View {
        DotLottiePlayerView(
            animation: DotLottieAnimation(
                fileName: kind.resourceName,
                config: AnimationConfig(autoplay: true, loop: false)
            )
        )
        .animationSpeed(1.0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityHidden(true)
    }
}
