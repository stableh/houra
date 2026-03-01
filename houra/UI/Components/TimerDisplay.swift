import SwiftUI

struct TimerDisplay: View {
    let mode: SessionMode
    let seconds: TimeInterval

    var body: some View {
        Text(timeString)
            .font(HouraTypography.displayTimer)
            .tracking(1.2)
            .foregroundStyle(HouraColor.textPrimary)
            .accessibilityLabel("\(accessibilityPrefix) \(timeString)")
    }

    private var accessibilityPrefix: String {
        switch mode {
        case .timer:
            return "Remaining time"
        case .stopwatch:
            return "Elapsed time"
        }
    }

    private var timeString: String {
        let totalSeconds = Int(max(seconds, 0))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%02d:%02d", minutes, seconds)
    }
}
