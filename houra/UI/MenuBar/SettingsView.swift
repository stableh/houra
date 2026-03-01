import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore
    @State private var miniPanelShapeSelection: MiniPanelShape = .square

    var body: some View {
        VStack(alignment: .leading, spacing: HouraSpacing.space12) {
            Text("Houra Settings")
                .font(HouraTypography.title)
                .foregroundStyle(HouraColor.textPrimary)

            Toggle("Auto show mini panel", isOn: $settingsStore.autoShowMiniPanelOnStart)
            Toggle("Start sound", isOn: $settingsStore.startSoundEnabled)
            Toggle("End sound", isOn: $settingsStore.endSoundEnabled)

            VStack(alignment: .leading, spacing: HouraSpacing.space4) {
                Text("Mini panel shape")
                    .font(HouraTypography.caption)
                    .foregroundStyle(HouraColor.textSecondary)

                Picker("Mini panel shape", selection: $miniPanelShapeSelection) {
                    ForEach(MiniPanelShape.allCases) { shape in
                        Text(shape.title).tag(shape)
                    }
                }
                .pickerStyle(.segmented)
            }

            Spacer()
        }
        .padding(HouraSpacing.space16)
        .frame(width: 360, height: 240)
        .background(HouraColor.bgBase)
        .tint(HouraColor.accent)
        .onAppear {
            miniPanelShapeSelection = settingsStore.miniPanelShape
        }
        .onChange(of: settingsStore.miniPanelShape) { _, newValue in
            if miniPanelShapeSelection != newValue {
                miniPanelShapeSelection = newValue
            }
        }
        .onChange(of: miniPanelShapeSelection) { _, newValue in
            if settingsStore.miniPanelShape == newValue {
                return
            }
            DispatchQueue.main.async {
                settingsStore.miniPanelShape = newValue
            }
        }
    }
}
