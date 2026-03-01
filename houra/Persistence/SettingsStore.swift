import Foundation
import Combine

@MainActor
final class SettingsStore: ObservableObject {
    @Published var autoShowMiniPanelOnStart: Bool {
        didSet { defaults.set(autoShowMiniPanelOnStart, forKey: Keys.autoShowMiniPanelOnStart) }
    }

    @Published var startSoundEnabled: Bool {
        didSet { defaults.set(startSoundEnabled, forKey: Keys.startSoundEnabled) }
    }

    @Published var endSoundEnabled: Bool {
        didSet { defaults.set(endSoundEnabled, forKey: Keys.endSoundEnabled) }
    }

    @Published var timerDurationPresets: [Int] {
        didSet {
            let normalized = Self.normalizedPresets(timerDurationPresets)
            if normalized != timerDurationPresets {
                timerDurationPresets = normalized
                return
            }
            defaults.set(normalized, forKey: Keys.timerDurationPresets)
        }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        autoShowMiniPanelOnStart = defaults.object(forKey: Keys.autoShowMiniPanelOnStart) as? Bool ?? false
        startSoundEnabled = defaults.object(forKey: Keys.startSoundEnabled) as? Bool ?? true
        endSoundEnabled = defaults.object(forKey: Keys.endSoundEnabled) as? Bool ?? true
        let storedPresets = defaults.array(forKey: Keys.timerDurationPresets) as? [Int] ?? [25, 45, 60, 90]
        timerDurationPresets = Self.normalizedPresets(storedPresets)
    }

    func updateTimerDurationPreset(at index: Int, minutes: Int) {
        guard timerDurationPresets.indices.contains(index) else {
            return
        }

        var updated = timerDurationPresets
        updated[index] = min(max(minutes, 1), 999)
        timerDurationPresets = updated
    }

    private static func normalizedPresets(_ presets: [Int]) -> [Int] {
        let fallback = [25, 45, 60, 90]
        guard presets.count == fallback.count else {
            return fallback
        }

        return presets.map { min(max($0, 1), 999) }
    }
}

private enum Keys {
    static let autoShowMiniPanelOnStart = "settings.autoShowMiniPanelOnStart"
    static let startSoundEnabled = "settings.startSoundEnabled"
    static let endSoundEnabled = "settings.endSoundEnabled"
    static let timerDurationPresets = "settings.timerDurationPresets"
}
