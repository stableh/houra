import AppKit
import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var viewModel: SessionViewModel
    @ObservedObject var settingsStore: SettingsStore

    @State private var customDurationInput = ""
    @FocusState private var isCustomDurationFocused: Bool
    @State private var isSettingsExpanded = false
    @State private var isEditingPresets = false
    @State private var presetInputs: [String] = []
    @State private var miniPanelShapeSelection: MiniPanelShape = .square
    @State private var timerDisplayStyleSelection: TimerDisplayStyle = .number

    var body: some View {
        VStack(alignment: .leading, spacing: HouraSpacing.space12) {
            HStack(spacing: HouraSpacing.space8) {
                Text("Houra")
                    .font(HouraTypography.Popover.header)
                    .foregroundStyle(HouraColor.textPrimary)

                Spacer(minLength: 0)

                Button {
                    NSApp.terminate(nil)
                } label: {
                    Image(systemName: "power")
                        .font(HouraTypography.Popover.icon)
                        .foregroundStyle(HouraColor.textTertiary)
                        .padding(HouraSpacing.space4)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Quit Houra")
            }

            modeSelector

            GoalField(text: $viewModel.goalInput)
                .onSubmit {
                    commitCustomDurationIfNeeded()
                    viewModel.startSession()
                }

            timerSection

            actionButtons

            if let completionMessage = viewModel.completionMessage, viewModel.state == .finished {
                Divider()
                    .overlay(HouraColor.divider)

                Text(completionMessage)
                    .font(HouraTypography.Popover.row)
                    .foregroundStyle(HouraColor.textSecondary)

                Text("Today \(viewModel.todayTotalTimeLabel) · Completed \(viewModel.todayCompletedSessionCount)")
                    .font(HouraTypography.Popover.meta)
                    .foregroundStyle(HouraColor.textTertiary)
            }

            settingsSection
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .frame(width: 360, alignment: .leading)
        .background(HouraColor.bgBase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(HouraColor.strokeSoft, lineWidth: 1)
        )
        .onAppear {
            customDurationInput = String(viewModel.selectedDurationMinutes)
            presetInputs = settingsStore.timerDurationPresets.map(String.init)
            miniPanelShapeSelection = settingsStore.miniPanelShape
            timerDisplayStyleSelection = settingsStore.timerDisplayStyle
            if timerDisplayStyleSelection != .number {
                miniPanelShapeSelection = .square
            }
            DispatchQueue.main.async {
                viewModel.enterReady()
            }
        }
        .onChange(of: isCustomDurationFocused) { _, focused in
            if !focused {
                commitCustomDurationIfNeeded()
            }
        }
        .onChange(of: viewModel.selectedDurationMinutes) { _, newValue in
            if isCustomDurationFocused {
                return
            }

            let next = String(newValue)
            if customDurationInput != next {
                customDurationInput = next
            }
        }
        .onChange(of: settingsStore.timerDurationPresets) { _, newValue in
            if !isEditingPresets {
                presetInputs = newValue.map(String.init)
            }
        }
        .onChange(of: settingsStore.miniPanelShape) { _, newValue in
            if miniPanelShapeSelection != newValue {
                miniPanelShapeSelection = newValue
            }
        }
        .onChange(of: miniPanelShapeSelection) { _, newValue in
            if newValue == .wide, timerDisplayStyleSelection != .number {
                timerDisplayStyleSelection = .number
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

    @ViewBuilder
    private var actionButtons: some View {
        if viewModel.state == .running || viewModel.state == .paused {
            HStack(spacing: HouraSpacing.space8) {
                iconActionButton(
                    systemName: viewModel.state == .running ? "pause.fill" : "play.fill",
                    accessibilityLabel: viewModel.state == .running ? "Pause session" : "Resume session"
                ) {
                    if viewModel.state == .running {
                        viewModel.pauseSession()
                    } else {
                        viewModel.resumeSession()
                    }
                }

                iconActionButton(
                    systemName: "stop.fill",
                    tint: HouraColor.danger,
                    stroke: HouraColor.danger.opacity(0.5),
                    background: HouraColor.bgBase,
                    accessibilityLabel: "End session"
                ) {
                    viewModel.endSession()
                }
            }
        } else {
            PrimaryButton(title: "Start") {
                commitCustomDurationIfNeeded()
                viewModel.startSession()
            }
            .houraGlow(viewModel.canStart)
            .disabled(!viewModel.canStart)
            .opacity(viewModel.canStart ? 1 : 0.55)
        }
    }

    private var modeSelector: some View {
        HStack(spacing: 0) {
            ForEach(SessionMode.allCases) { mode in
                Button {
                    guard viewModel.canStart else { return }
                    viewModel.sessionMode = mode
                } label: {
                    Text(mode.title)
                        .font(HouraTypography.Popover.control)
                        .foregroundStyle(viewModel.sessionMode == mode ? HouraColor.textPrimary : HouraColor.textTertiary)
                        .padding(.vertical, HouraSpacing.space8)
                        .frame(maxWidth: .infinity)
                        .background(viewModel.sessionMode == mode ? HouraColor.accent : .clear)
                        .houraGlow(viewModel.sessionMode == mode)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .opacity(viewModel.canStart ? 1 : 0.55)
            }
        }
        .padding(3)
        .background(HouraColor.bgBase)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(HouraColor.strokeSoft, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: HouraSpacing.space8) {
            Button {
                isSettingsExpanded.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: isSettingsExpanded ? "chevron.down" : "chevron.right")
                        .font(HouraTypography.Popover.meta.weight(.semibold))
                    Text("Settings")
                        .font(HouraTypography.Popover.section)
                }
                .foregroundStyle(HouraColor.textSecondary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isSettingsExpanded {
                VStack(alignment: .leading, spacing: HouraSpacing.space8) {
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
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .controlSize(.small)
                        .fixedSize(horizontal: true, vertical: false)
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
                        .controlSize(.small)
                        .fixedSize(horizontal: true, vertical: false)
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

                    SecondaryButton(title: "Show Mini Panel") {
                        viewModel.showMiniPanel()
                    }
                }
            }
        }
        .tint(HouraColor.accent)
        .frame(maxWidth: .infinity, alignment: .leading)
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
        .frame(maxWidth: .infinity)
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
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var timerSection: some View {
        if viewModel.sessionMode == .timer {
            VStack(alignment: .leading, spacing: HouraSpacing.space8) {
                durationHeader

                if isEditingPresets {
                    editablePresetRow
                } else {
                    DurationPresetPicker(
                        presets: settingsStore.timerDurationPresets,
                        selectedMinutes: $viewModel.selectedDurationMinutes
                    )
                }

                customDurationInputRow
            }
        }
    }

    private var durationHeader: some View {
        HStack(spacing: HouraSpacing.space8) {
            Text("Duration")
                .font(HouraTypography.Popover.section)
                .foregroundStyle(HouraColor.textTertiary)

            Spacer(minLength: 0)

            if isEditingPresets {
                Button {
                    savePresetEditing()
                } label: {
                    Image(systemName: "externaldrive.fill")
                        .font(HouraTypography.Popover.icon)
                        .foregroundStyle(HouraColor.textPrimary)
                        .padding(.vertical, HouraSpacing.space4)
                        .padding(.horizontal, HouraSpacing.space8)
                        .background(HouraColor.accentMuted)
                        .houraGlow(canSavePresets, radius: 5)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!canSavePresets)
                .opacity(canSavePresets ? 1 : 0.5)
                .accessibilityLabel("Save duration presets")
            } else {
                Button {
                    startPresetEditing()
                } label: {
                    Image(systemName: "gearshape")
                        .font(HouraTypography.Popover.icon)
                        .foregroundStyle(HouraColor.textTertiary)
                        .padding(.vertical, HouraSpacing.space4)
                        .padding(.horizontal, HouraSpacing.space8)
                        .background(HouraColor.bgBase)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(HouraColor.strokeSoft, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit duration presets")
            }
        }
    }

    private var customDurationInputRow: some View {
        HStack(spacing: HouraSpacing.space8) {
            Text("Custom")
                .font(HouraTypography.Popover.row)
                .foregroundStyle(HouraColor.textSecondary)

            TextField("Minutes", text: $customDurationInput)
                .textFieldStyle(.plain)
                .font(HouraTypography.Popover.row)
                .foregroundStyle(HouraColor.textPrimary)
                .padding(.vertical, HouraSpacing.space4)
                .padding(.horizontal, HouraSpacing.space8)
                .frame(width: 84)
                .background(HouraColor.bgBase)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(HouraColor.strokeSoft, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .focused($isCustomDurationFocused)
                .onChange(of: customDurationInput) { _, newValue in
                    sanitizeCustomInput(newValue)
                }
                .onSubmit {
                    commitCustomDurationIfNeeded()
                }

            Text("min")
                .font(HouraTypography.Popover.row)
                .foregroundStyle(HouraColor.textSecondary)
        }
    }

    private var editablePresetRow: some View {
        HStack(spacing: HouraSpacing.space8) {
            ForEach(settingsStore.timerDurationPresets.indices, id: \.self) { index in
                TextField("min", text: presetBinding(for: index))
                    .textFieldStyle(.plain)
                    .font(HouraTypography.Popover.control)
                    .foregroundStyle(HouraColor.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, HouraSpacing.space8)
                    .padding(.horizontal, HouraSpacing.space8)
                    .frame(maxWidth: .infinity)
                    .background(HouraColor.bgBase)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(HouraColor.accentMuted, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private func presetBinding(for index: Int) -> Binding<String> {
        Binding(
            get: {
                guard presetInputs.indices.contains(index) else {
                    return ""
                }
                return presetInputs[index]
            },
            set: { newValue in
                while presetInputs.count < settingsStore.timerDurationPresets.count {
                    presetInputs.append("")
                }

                let digits = String(newValue.filter(\.isNumber).prefix(3))
                presetInputs[index] = digits
            }
        )
    }

    private var canSavePresets: Bool {
        let count = settingsStore.timerDurationPresets.count
        guard presetInputs.count >= count else {
            return false
        }

        return presetInputs.prefix(count).allSatisfy { raw in
            guard let minutes = Int(raw), minutes > 0 else {
                return false
            }
            return true
        }
    }

    private func startPresetEditing() {
        presetInputs = settingsStore.timerDurationPresets.map(String.init)
        isEditingPresets = true
    }

    private func savePresetEditing() {
        guard canSavePresets else {
            return
        }

        let previousPresets = settingsStore.timerDurationPresets
        let count = previousPresets.count
        let nextPresets = presetInputs.prefix(count).map { raw in
            let parsed = Int(raw) ?? 1
            return min(max(parsed, 1), 999)
        }

        settingsStore.timerDurationPresets = nextPresets

        if let selectedIndex = previousPresets.firstIndex(of: viewModel.selectedDurationMinutes),
           selectedIndex < nextPresets.count {
            viewModel.selectedDurationMinutes = nextPresets[selectedIndex]
        }

        presetInputs = nextPresets.map(String.init)
        isEditingPresets = false
    }

    private func sanitizeCustomInput(_ rawValue: String) {
        let digits = rawValue.filter(\.isNumber)
        if digits != rawValue {
            customDurationInput = digits
        }
    }

    private func commitCustomDurationIfNeeded() {
        guard viewModel.sessionMode == .timer else {
            return
        }

        let digits = customDurationInput.filter(\.isNumber)
        guard !digits.isEmpty else {
            customDurationInput = String(viewModel.selectedDurationMinutes)
            return
        }

        if let minutes = Int(digits) {
            let clamped = min(max(minutes, 1), 999)
            viewModel.selectedDurationMinutes = clamped
        }

        customDurationInput = String(viewModel.selectedDurationMinutes)
    }

    private func iconActionButton(
        systemName: String,
        tint: Color = HouraColor.textPrimary,
        stroke: Color = HouraColor.strokeSoft,
        background: Color = HouraColor.accentMuted,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(HouraTypography.Popover.control)
                .foregroundStyle(tint)
                .frame(maxWidth: .infinity)
                .padding(.vertical, HouraSpacing.space8)
                .background(background)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(stroke, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
