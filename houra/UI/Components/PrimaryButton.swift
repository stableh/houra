import SwiftUI

struct PrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void

    @State private var isPressed = false

    init(title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Spacer(minLength: 0)
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(0.7)
                        .tint(HouraColor.textPrimary)
                } else {
                    Text(title)
                        .font(HouraTypography.body.weight(.semibold))
                        .foregroundStyle(HouraColor.textPrimary)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, HouraSpacing.space8)
            .background(HouraColor.accent)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.985 : 1)
        .brightness(isPressed ? -0.08 : 0)
        .animation(.easeOut(duration: 0.16), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
