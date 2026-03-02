import SwiftUI

struct SecondaryButton: View {
    let title: String
    let role: ButtonRole?
    let action: () -> Void

    init(title: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.title = title
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(role: role, action: action) {
            Text(title)
                .font(HouraTypography.Popover.meta.weight(.semibold))
                .foregroundStyle(role == .destructive ? HouraColor.danger : HouraColor.textSecondary)
                .padding(.vertical, HouraSpacing.space4)
                .padding(.horizontal, HouraSpacing.space8)
                .background(HouraColor.bgBase)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(HouraColor.strokeSoft, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
