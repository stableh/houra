import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let appIconManager = AppIconManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        appIconManager.start()
    }
}

private final class AppIconManager {
    private enum IconName {
        static let dark = "AppLogoDark"
        static let light = "AppLogoLight"
    }

    private var isObserving = false

    func start() {
        guard !isObserving else { return }
        isObserving = true
        applyCurrentAppearanceIcon()

        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleAppearanceChanged(_:)),
            name: Notification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil
        )
    }

    deinit {
        DistributedNotificationCenter.default().removeObserver(self)
    }

    @objc
    private func handleAppearanceChanged(_ notification: Notification) {
        applyCurrentAppearanceIcon()
    }

    private func applyCurrentAppearanceIcon() {
        let isDarkMode = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        let preferred = isDarkMode ? IconName.dark : IconName.light

        if let image = NSImage(named: preferred) ?? NSImage(named: IconName.dark) {
            NSApp.applicationIconImage = image
        }
    }
}
