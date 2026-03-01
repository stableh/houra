import XCTest
@testable import houra

final class houraTests: XCTestCase {

    @MainActor
    func testSessionStateMachineTransitions() {
        var machine = SessionStateMachine()

        XCTAssertEqual(machine.state, .idle)
        XCTAssertTrue(machine.transition(.enterReady))
        XCTAssertEqual(machine.state, .ready)

        XCTAssertTrue(machine.transition(.start))
        XCTAssertEqual(machine.state, .running)

        XCTAssertTrue(machine.transition(.pause))
        XCTAssertEqual(machine.state, .paused)

        XCTAssertTrue(machine.transition(.resume))
        XCTAssertEqual(machine.state, .running)

        XCTAssertTrue(machine.transition(.finish))
        XCTAssertEqual(machine.state, .finished)

        XCTAssertTrue(machine.transition(.reset))
        XCTAssertEqual(machine.state, .ready)
    }

    @MainActor
    func testSessionViewModelStartPauseResumeEndFlow() {
        let defaults = isolatedDefaults()
        let settingsStore = SettingsStore(defaults: defaults)

        let timer = FakeTimerEngine()
        let panel = FakeMiniPanelCoordinator()
        let sound = FakeSoundPlayer()

        let viewModel = SessionViewModel(
            timerEngine: timer,
            settingsStore: settingsStore,
            panelCoordinator: panel,
            soundEffectPlayer: sound
        )
        _ = Unmanaged.passRetained(viewModel)

        viewModel.enterReady()
        viewModel.goalInput = "Write architecture notes"
        viewModel.selectedDurationMinutes = 45

        viewModel.startSession()

        XCTAssertEqual(viewModel.state, .running)
        XCTAssertEqual(viewModel.sessionMode, .timer)
        XCTAssertEqual(timer.startedDuration, 45 * 60)
        XCTAssertEqual(timer.startedMode, .timer)
        XCTAssertTrue(sound.didPlayStart)
        XCTAssertEqual(panel.showCount, 0)

        timer.pauseRemaining = 1200
        viewModel.pauseSession()
        XCTAssertEqual(viewModel.state, .paused)
        XCTAssertEqual(viewModel.remainingSeconds, 1200)
        XCTAssertEqual(timer.pausedMode, .timer)

        viewModel.resumeSession()
        XCTAssertEqual(viewModel.state, .running)
        XCTAssertEqual(timer.resumedRemaining, 1200)
        XCTAssertEqual(timer.resumedMode, .timer)

        viewModel.endSession()
        XCTAssertEqual(viewModel.state, .ready)
        XCTAssertTrue(sound.didPlayEnd)
        XCTAssertNil(viewModel.completionMessage)
        XCTAssertEqual(panel.hideCount, 1)
    }

    @MainActor
    func testSessionViewModelFinishIncrementsCompletedCount() {
        let defaults = isolatedDefaults()
        let settingsStore = SettingsStore(defaults: defaults)

        let timer = FakeTimerEngine()
        let panel = FakeMiniPanelCoordinator()
        let sound = FakeSoundPlayer()

        let viewModel = SessionViewModel(
            timerEngine: timer,
            settingsStore: settingsStore,
            panelCoordinator: panel,
            soundEffectPlayer: sound
        )
        _ = Unmanaged.passRetained(viewModel)

        viewModel.enterReady()
        viewModel.selectedDurationMinutes = 25
        viewModel.startSession()

        timer.emitTick(0)
        timer.emitFinish()

        XCTAssertEqual(viewModel.state, .finished)
        XCTAssertEqual(viewModel.todayCompletedSessionCount, 1)
        XCTAssertEqual(viewModel.completionMessage, "한 세션 완료했습니다.")
    }

    @MainActor
    func testSessionViewModelStopwatchFlow() {
        let defaults = isolatedDefaults()
        let settingsStore = SettingsStore(defaults: defaults)

        let timer = FakeTimerEngine()
        let panel = FakeMiniPanelCoordinator()
        let sound = FakeSoundPlayer()

        let viewModel = SessionViewModel(
            timerEngine: timer,
            settingsStore: settingsStore,
            panelCoordinator: panel,
            soundEffectPlayer: sound
        )
        _ = Unmanaged.passRetained(viewModel)

        viewModel.enterReady()
        viewModel.sessionMode = .stopwatch
        viewModel.goalInput = "Deep work"

        viewModel.startSession()
        XCTAssertEqual(viewModel.state, .running)
        XCTAssertEqual(timer.startedMode, .stopwatch)
        XCTAssertEqual(timer.startedDuration, 0)

        timer.pauseRemaining = 95
        viewModel.pauseSession()
        XCTAssertEqual(viewModel.state, .paused)
        XCTAssertEqual(viewModel.remainingSeconds, 95)
        XCTAssertEqual(timer.pausedMode, .stopwatch)

        viewModel.resumeSession()
        XCTAssertEqual(viewModel.state, .running)
        XCTAssertEqual(timer.resumedMode, .stopwatch)
        XCTAssertEqual(timer.resumedRemaining, 95)

        viewModel.endSession()
        XCTAssertEqual(viewModel.state, .ready)
        XCTAssertEqual(Int(viewModel.todayTotalSeconds), 95)
        XCTAssertEqual(panel.hideCount, 1)
    }

    private func isolatedDefaults() -> UserDefaults {
        let suiteName = "houra.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }
}

private final class FakeTimerEngine: TimerEngineProtocol {
    var onTick: ((TimeInterval) -> Void)?
    var onFinish: (() -> Void)?

    var startedMode: SessionMode?
    var startedDuration: TimeInterval?
    var pausedMode: SessionMode?
    var pauseRemaining: TimeInterval = 0
    var resumedMode: SessionMode?
    var resumedRemaining: TimeInterval?

    func start(mode: SessionMode, seconds: TimeInterval) {
        startedMode = mode
        startedDuration = seconds
    }

    func pause(mode: SessionMode) -> TimeInterval {
        pausedMode = mode
        return pauseRemaining
    }

    func resume(mode: SessionMode, seconds: TimeInterval) {
        resumedMode = mode
        resumedRemaining = seconds
    }

    func stop() {}

    func emitTick(_ remaining: TimeInterval) {
        onTick?(remaining)
    }

    func emitFinish() {
        onFinish?()
    }
}

@MainActor
private final class FakeMiniPanelCoordinator: MiniPanelCoordinating {
    var showCount = 0
    var hideCount = 0

    func show(viewModel: SessionViewModel, shape: MiniPanelShape) {
        showCount += 1
    }

    func hide() {
        hideCount += 1
    }
}

@MainActor
private final class FakeSoundPlayer: SoundEffectPlaying {
    var didPlayStart = false
    var didPlayEnd = false

    func playStart() {
        didPlayStart = true
    }

    func playEnd() {
        didPlayEnd = true
    }
}
