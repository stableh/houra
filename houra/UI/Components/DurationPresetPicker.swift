import SwiftUI

struct DurationPresetPicker: View {
    let presets: [Int]
    @Binding var selectedMinutes: Int

    var body: some View {
        HStack(spacing: HouraSpacing.space8) {
            ForEach(Array(presets.enumerated()), id: \.offset) { _, minutes in
                Button {
                    selectedMinutes = minutes
                } label: {
                    Text("\(minutes)")
                        .font(HouraTypography.caption.weight(.semibold))
                        .foregroundStyle(selectedMinutes == minutes ? HouraColor.textPrimary : HouraColor.textTertiary)
                        .padding(.vertical, HouraSpacing.space8)
                        .frame(maxWidth: .infinity)
                        .background(selectedMinutes == minutes ? HouraColor.accent : HouraColor.bgBase)
                        .houraGlow(selectedMinutes == minutes)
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
        .accessibilityLabel("Session duration presets")
    }
}
