import SwiftUI

struct TimerDisplay: View {
    let mode: SessionMode
    let seconds: TimeInterval
    let style: TimerDisplayStyle
    let progress: Double?
    var ringDiameter: CGFloat = 92

    private var effectiveStyle: TimerDisplayStyle {
        // Stopwatch is elapsed-time first; circular progress is timer-only.
        mode == .stopwatch ? .number : style
    }

    private var remainingProgress: Double {
        min(max(progress ?? 0, 0), 1)
    }

    private var elapsedProgress: Double {
        1 - remainingProgress
    }

    var body: some View {
        Group {
            switch effectiveStyle {
            case .number:
                timeLabel
            case .pomodoro:
                pomodoroDisk(showTimeLabel: false)
            case .numberAndPomodoro:
                pomodoroDisk(showTimeLabel: true)
            }
        }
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

    private var timeLabel: some View {
        Text(timeString)
            .font(HouraTypography.displayTimer)
            .tracking(1.2)
            .foregroundStyle(HouraColor.textPrimary)
    }

    private func pomodoroDisk(showTimeLabel: Bool) -> some View {
        ZStack {
            Circle()
                .fill(HouraColor.accent)

            PomodoroSliceShape(progress: elapsedProgress)
                .fill(HouraColor.bgElevated)
                .animation(.easeInOut(duration: 0.2), value: elapsedProgress)

            if showTimeLabel {
                Circle()
                    .fill(HouraColor.bgBase)
                    .frame(width: ringDiameter * 0.52, height: ringDiameter * 0.52)

                VStack(spacing: 1) {
                    Text(timeString)
                        .font(HouraTypography.caption.weight(.semibold))
                        .tracking(0.8)
                        .foregroundStyle(HouraColor.textPrimary)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                }
            }
        }
        .frame(width: ringDiameter, height: ringDiameter)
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

private struct PomodoroSliceShape: Shape {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let clamped = min(max(progress, 0), 1)
        guard clamped > 0 else { return Path() }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let start = Angle.degrees(-90)
        let end = Angle.degrees(-90 + (360 * clamped))

        var path = Path()
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: start, endAngle: end, clockwise: false)
        path.closeSubpath()
        return path
    }
}
