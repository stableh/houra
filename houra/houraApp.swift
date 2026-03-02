import SwiftUI

@main
struct houraApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @StateObject private var settingsStore: SettingsStore
    @StateObject private var sessionViewModel: SessionViewModel

    init() {
        let settingsStore = SettingsStore()
        let timerEngine = TimerEngine()
        let panelCoordinator = MiniPanelCoordinator()
        let soundEffectPlayer = SoundEffectPlayer()
        let notificationSender = SessionNotificationSender()

        let sessionViewModel = SessionViewModel(
            timerEngine: timerEngine,
            settingsStore: settingsStore,
            panelCoordinator: panelCoordinator,
            soundEffectPlayer: soundEffectPlayer,
            notificationSender: notificationSender
        )

        notificationSender.requestAuthorizationIfNeeded()

        _settingsStore = StateObject(wrappedValue: settingsStore)
        _sessionViewModel = StateObject(wrappedValue: sessionViewModel)
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarPopoverView(
                viewModel: sessionViewModel,
                settingsStore: settingsStore
            )
        } label: {
            Text(sessionViewModel.menuBarTimeText)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .contextMenu {
                    Button("Quit Houra") {
                        NSApp.terminate(nil)
                    }
                    .keyboardShortcut("q")
                }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(settingsStore: settingsStore)
        }
    }
}
