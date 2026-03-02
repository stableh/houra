import Foundation

protocol TimerEngineProtocol: AnyObject {
    var onTick: ((TimeInterval) -> Void)? { get set }
    var onFinish: (() -> Void)? { get set }

    func start(mode: SessionMode, seconds: TimeInterval)
    func pause(mode: SessionMode) -> TimeInterval
    func resume(mode: SessionMode, seconds: TimeInterval)
    func stop()
}

final class TimerEngine: TimerEngineProtocol {
    var onTick: ((TimeInterval) -> Void)?
    var onFinish: (() -> Void)?

    private var timer: Timer?
    private var mode: SessionMode?

    private var endDate: Date?
    private var startDate: Date?
    private var baseElapsedSeconds: TimeInterval = 0

    func start(mode: SessionMode, seconds: TimeInterval) {
        stop()
        self.mode = mode
        configureModeState(mode: mode, seconds: seconds)
        publishTick()
        startTicking()
    }

    func pause(mode: SessionMode) -> TimeInterval {
        guard self.mode == mode else {
            return 0
        }

        let value = currentValue(for: mode)

        timer?.invalidate()
        timer = nil
        endDate = nil
        startDate = nil
        if mode == .stopwatch {
            baseElapsedSeconds = value
        }

        onTick?(value)

        return value
    }

    func resume(mode: SessionMode, seconds: TimeInterval) {
        if mode == .timer, seconds <= 0 {
            stop()
            onTick?(0)
            onFinish?()
            return
        }

        timer?.invalidate()
        timer = nil

        self.mode = mode
        configureModeState(mode: mode, seconds: seconds)

        publishTick()
        startTicking()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        mode = nil
        endDate = nil
        startDate = nil
        baseElapsedSeconds = 0
    }

    private func publishTick() {
        guard let mode else {
            return
        }

        let value = currentValue(for: mode)
        onTick?(value)

        if mode == .timer, value <= 0 {
            stop()
            onFinish?()
        }
    }

    private func startTicking() {
        // UI displays whole seconds only, so 1s ticks are enough and much lighter.
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.publishTick()
        }

        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func configureModeState(mode: SessionMode, seconds: TimeInterval) {
        switch mode {
        case .timer:
            endDate = Date().addingTimeInterval(max(0, seconds))
            startDate = nil
            baseElapsedSeconds = 0
        case .stopwatch:
            endDate = nil
            baseElapsedSeconds = max(0, seconds)
            startDate = Date()
        }
    }

    private func currentValue(for mode: SessionMode) -> TimeInterval {
        switch mode {
        case .timer:
            return currentRemaining()
        case .stopwatch:
            return currentElapsed()
        }
    }

    private func currentRemaining() -> TimeInterval {
        guard let endDate else {
            return 0
        }

        return max(0, endDate.timeIntervalSinceNow)
    }

    private func currentElapsed() -> TimeInterval {
        guard let startDate else {
            return baseElapsedSeconds
        }

        return max(0, baseElapsedSeconds + Date().timeIntervalSince(startDate))
    }
}
