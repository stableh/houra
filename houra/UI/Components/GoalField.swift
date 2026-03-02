import SwiftUI

struct GoalField: View {
    @Binding var text: String

    var body: some View {
        TextField("What are you focusing on?", text: $text)
            .textFieldStyle(.plain)
            .font(HouraTypography.Popover.row)
            .foregroundStyle(HouraColor.textPrimary)
            .padding(.vertical, HouraSpacing.space8)
            .padding(.horizontal, HouraSpacing.space8)
            .background(HouraColor.bgBase)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(HouraColor.strokeSoft, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .accessibilityLabel("Session goal")
    }
}
