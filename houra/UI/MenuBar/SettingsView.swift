import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore
    @State private var miniPanelShapeSelection: MiniPanelShape = .square
    @State private var timerDisplayStyleSelection: TimerDisplayStyle = .number

    var body: some View {
        VStack(alignment: .leading, spacing: HouraSpacing.space12) {
            Text("Houra Settings")
                .font(HouraTypography.Popover.header)
                .foregroundStyle(HouraColor.textPrimary)

            settingsToggleRow(
                title: "Auto show mini panel",
                isOn: $settingsStore.autoShowMiniPanelOnStart
            )
            settingsToggleRow(
                title: "Start sound",
                isOn: $settingsStore.startSoundEnabled
            )
            settingsToggleRow(
                title: "End sound",
                isOn: $settingsStore.endSoundEnabled
            )

            settingsOptionRow(title: "Mini panel shape") {
                Picker("Mini panel shape", selection: $miniPanelShapeSelection) {
                    ForEach(MiniPanelShape.allCases) { shape in
                        Text(shape.title).tag(shape)
                            .disabled(timerDisplayStyleSelection != .number && shape == .wide)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 190)
                .controlSize(.small)
                .houraGlow(true, radius: 5)
            }

            settingsOptionRow(title: "Timer display") {
                Picker("Timer display", selection: $timerDisplayStyleSelection) {
                    ForEach(TimerDisplayStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 190)
                .controlSize(.small)
                .houraGlow(true, radius: 5)
            }

            settingsToggleRow(
                title: "Mini panel translucency",
                isOn: $settingsStore.miniPanelTranslucencyEnabled
            )

            if settingsStore.miniPanelTranslucencyEnabled {
                VStack(alignment: .leading, spacing: HouraSpacing.space4) {
                    HStack {
                        Text("Opacity")
                            .font(HouraTypography.Popover.meta)
                            .foregroundStyle(HouraColor.textSecondary)
                        Spacer(minLength: 0)
                        Text("\(Int((settingsStore.miniPanelElementsOpacity * 100).rounded()))%")
                            .font(HouraTypography.Popover.meta)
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

    private func settingsToggleRow(title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: HouraSpacing.space8) {
            Text(title)
                .font(HouraTypography.Popover.row)
                .foregroundStyle(HouraColor.textSecondary)
            Spacer(minLength: 0)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(HouraColor.accent)
                .controlSize(.small)
                .houraGlow(isOn.wrappedValue, radius: 5)
        }
    }

    private func settingsOptionRow<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(alignment: .center, spacing: HouraSpacing.space8) {
            Text(title)
                .font(HouraTypography.Popover.row)
                .foregroundStyle(HouraColor.textSecondary)
            Spacer(minLength: 0)
            content()
        }
    }
}
