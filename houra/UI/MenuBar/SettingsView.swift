import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: HouraSpacing.space12) {
            Text("Houra Settings")
                .font(HouraTypography.title)
                .foregroundStyle(HouraColor.textPrimary)

            Toggle("Auto show mini panel", isOn: $settingsStore.autoShowMiniPanelOnStart)
            Toggle("Start sound", isOn: $settingsStore.startSoundEnabled)
            Toggle("End sound", isOn: $settingsStore.endSoundEnabled)

            Spacer()
        }
        .padding(HouraSpacing.space16)
        .frame(width: 360, height: 240)
        .background(HouraColor.bgBase)
        .tint(HouraColor.accent)
    }
}
