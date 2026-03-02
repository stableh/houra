import SwiftUI

enum HouraTypography {
    static let displayTimer = Font.system(size: 36, weight: .semibold, design: .monospaced)
    static let title = Font.system(size: 16, weight: .semibold)
    static let body = Font.system(size: 13, weight: .regular)
    static let caption = Font.system(size: 11, weight: .regular)

    enum Popover {
        // Top-level labels such as app name/title.
        static let header = Font.system(size: 16, weight: .semibold)
        // Section labels such as "Duration", "Settings".
        static let section = Font.system(size: 12, weight: .semibold)
        // Text fields and row labels.
        static let row = Font.system(size: 13, weight: .regular)
        // Interactive controls: segmented buttons, preset buttons, primary actions.
        static let control = Font.system(size: 13, weight: .semibold)
        // Secondary metadata and hints.
        static let meta = Font.system(size: 11, weight: .regular)
        // Small icon-only controls.
        static let icon = Font.system(size: 11, weight: .semibold)
    }
}
