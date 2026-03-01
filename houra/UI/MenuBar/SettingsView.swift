import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore
    @State private var miniPanelShapeSelection: MiniPanelShape = .square
    @State private var timerDisplayStyleSelection: TimerDisplayStyle = .number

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
                            .disabled(timerDisplayStyleSelection != .number && shape == .wide)
                    }
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: HouraSpacing.space4) {
                Text("Timer display")
                    .font(HouraTypography.caption)
                    .foregroundStyle(HouraColor.textSecondary)

                Picker("Timer display", selection: $timerDisplayStyleSelection) {
                    ForEach(TimerDisplayStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .pickerStyle(.segmented)
            }

            Toggle("Mini panel translucency", isOn: $settingsStore.miniPanelTranslucencyEnabled)

            if settingsStore.miniPanelTranslucencyEnabled {
                VStack(alignment: .leading, spacing: HouraSpacing.space4) {
                    HStack {
                        Text("Opacity")
                            .font(HouraTypography.caption)
                            .foregroundStyle(HouraColor.textSecondary)
                        Spacer(minLength: 0)
                        Text("\(Int((settingsStore.miniPanelElementsOpacity * 100).rounded()))%")
                            .font(HouraTypography.caption)
                            .foregroundStyle(HouraColor.textTertiary)
                    }

                    Slider(value: $settingsStore.miniPanelElementsOpacity, in: 0.2...1.0)
                }
            }

            Spacer()
        }
        .padding(HouraSpacing.space16)
        .frame(width: 360, height: 240)
        .background(HouraColor.bgBase)
        .tint(HouraColor.accent)
        .onAppear {
            miniPanelShapeSelection = settingsStore.miniPanelShape
            timerDisplayStyleSelection = settingsStore.timerDisplayStyle
            if timerDisplayStyleSelection != .number {
                miniPanelShapeSelection = .square
            }
        }
        .onChange(of: settingsStore.miniPanelShape) { _, newValue in
            if miniPanelShapeSelection != newValue {
                miniPanelShapeSelection = newValue
            }
        }
        .onChange(of: miniPanelShapeSelection) { _, newValue in
            if timerDisplayStyleSelection != .number, newValue != .square {
                miniPanelShapeSelection = .square
                return
            }
            if settingsStore.miniPanelShape == newValue {
                return
            }
            DispatchQueue.main.async {
                settingsStore.miniPanelShape = newValue
            }
        }
        .onChange(of: settingsStore.timerDisplayStyle) { _, newValue in
            if timerDisplayStyleSelection != newValue {
                timerDisplayStyleSelection = newValue
            }
        }
        .onChange(of: timerDisplayStyleSelection) { _, newValue in
            if newValue != .number, miniPanelShapeSelection != .square {
                miniPanelShapeSelection = .square
            }
            if settingsStore.timerDisplayStyle == newValue {
                return
            }
            DispatchQueue.main.async {
                settingsStore.timerDisplayStyle = newValue
            }
        }
    }
}
