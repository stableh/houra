import Foundation
import Combine
import CoreGraphics

enum MiniPanelShape: String, CaseIterable, Identifiable {
    case square
    case wide

    var id: String { rawValue }

    var title: String {
        switch self {
        case .square:
            return "Square"
        case .wide:
            return "Wide"
        }
    }

    var panelSize: CGSize {
        switch self {
        case .square:
            return CGSize(width: 200, height: 200)
        case .wide:
            return CGSize(width: 200, height: 150)
        }
    }
}

enum TimerDisplayStyle: String, CaseIterable, Identifiable {
    case number
    case pomodoro
    case numberAndPomodoro

    var id: String { rawValue }

    var title: String {
        switch self {
        case .number:
            return "Number"
        case .pomodoro:
            return "Pomodoro"
        case .numberAndPomodoro:
            return "Both"
        }
    }
}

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

    @Published var miniPanelShape: MiniPanelShape {
        didSet {
            if timerDisplayStyle != .number, miniPanelShape != .square {
                miniPanelShape = .square
                return
            }
            defaults.set(miniPanelShape.rawValue, forKey: Keys.miniPanelShape)
        }
    }

    @Published var timerDisplayStyle: TimerDisplayStyle {
        didSet {
            defaults.set(timerDisplayStyle.rawValue, forKey: Keys.timerDisplayStyle)
            if timerDisplayStyle != .number, miniPanelShape != .square {
                miniPanelShape = .square
            }
        }
    }

    @Published var miniPanelTranslucencyEnabled: Bool {
        didSet { defaults.set(miniPanelTranslucencyEnabled, forKey: Keys.miniPanelTranslucencyEnabled) }
    }

    @Published var miniPanelElementsOpacity: Double {
        didSet {
            let clamped = min(max(miniPanelElementsOpacity, 0.2), 1.0)
            if clamped != miniPanelElementsOpacity {
                miniPanelElementsOpacity = clamped
                return
            }
            defaults.set(clamped, forKey: Keys.miniPanelElementsOpacity)
        }
    }

    @Published var timerDurationPresets: [Int] {
        didSet {
            defaults.set(timerDurationPresets, forKey: Keys.timerDurationPresets)
        }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        autoShowMiniPanelOnStart = defaults.object(forKey: Keys.autoShowMiniPanelOnStart) as? Bool ?? false
        startSoundEnabled = defaults.object(forKey: Keys.startSoundEnabled) as? Bool ?? true
        endSoundEnabled = defaults.object(forKey: Keys.endSoundEnabled) as? Bool ?? true
        miniPanelTranslucencyEnabled = defaults.object(forKey: Keys.miniPanelTranslucencyEnabled) as? Bool ?? false
        let storedOpacity = defaults.object(forKey: Keys.miniPanelElementsOpacity) as? Double ?? 0.75
        miniPanelElementsOpacity = min(max(storedOpacity, 0.2), 1.0)
        let storedShape = defaults.string(forKey: Keys.miniPanelShape) ?? MiniPanelShape.square.rawValue
        miniPanelShape = MiniPanelShape(rawValue: storedShape) ?? .square
        let storedDisplayStyle = defaults.string(forKey: Keys.timerDisplayStyle) ?? TimerDisplayStyle.number.rawValue
        timerDisplayStyle = TimerDisplayStyle(rawValue: storedDisplayStyle) ?? .number
        let storedPresets = defaults.array(forKey: Keys.timerDurationPresets) as? [Int] ?? [25, 45, 60, 90]
        timerDurationPresets = Self.normalizedPresets(storedPresets)
        if timerDisplayStyle != .number {
            miniPanelShape = .square
        }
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
    static let miniPanelShape = "settings.miniPanelShape"
    static let timerDisplayStyle = "settings.timerDisplayStyle"
    static let miniPanelTranslucencyEnabled = "settings.miniPanelTranslucencyEnabled"
    static let miniPanelElementsOpacity = "settings.miniPanelElementsOpacity"
    static let timerDurationPresets = "settings.timerDurationPresets"
}
