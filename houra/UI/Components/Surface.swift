import SwiftUI

struct Surface<Content: View>: View {
    let useMaterial: Bool
    let contentPadding: CGFloat
    let backgroundOpacity: Double
    let content: Content

    init(
        useMaterial: Bool = false,
        contentPadding: CGFloat = HouraSpacing.space12,
        backgroundOpacity: Double = 1.0,
        @ViewBuilder content: () -> Content
    ) {
        self.useMaterial = useMaterial
        self.contentPadding = contentPadding
        self.backgroundOpacity = min(max(backgroundOpacity, 0), 1)
        self.content = content()
    }

    var body: some View {
        content
            .padding(contentPadding)
            .background(backgroundView)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(HouraColor.strokeSoft.opacity(backgroundOpacity), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private var backgroundView: some View {
        if useMaterial {
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .background(HouraColor.bgOverlay.opacity(backgroundOpacity))
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(HouraColor.bgElevated.opacity(backgroundOpacity))
        }
    }
}
