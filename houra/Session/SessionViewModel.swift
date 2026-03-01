import Combine
import Foundation

enum FinishedAnimationKind: Equatable {
    case success

    var resourceName: String {
        switch self {
        case .success:
            return "success"
        }
    }
}

@MainActor
final class SessionViewModel: ObservableObject {
    @Published private(set) var state: SessionState
    @Published var sessionMode: SessionMode
    @Published var goalInput: String
    @Published var selectedDurationMinutes: Int

    @Published private(set) var remainingSeconds: TimeInterval
    @Published private(set) var activeGoal: String

    @Published private(set) var completionMessage: String?
    @Published private(set) var finishedAnimationKind: FinishedAnimationKind?
    @Published private(set) var finishedAnimationReplayID: UUID
    @Published private(set) var todayTotalSeconds: TimeInterval
    @Published private(set) var todayCompletedSessionCount: Int

    private var stateMachine = SessionStateMachine()
    private let timerEngine: TimerEngineProtocol
    private let settingsStore: SettingsStore
    private let panelCoordinator: MiniPanelCoordinating
    private let soundEffectPlayer: SoundEffectPlaying
    private let notificationSender: SessionNotificationSending
    private var cancellables = Set<AnyCancellable>()
    private var isMiniPanelVisible = false

    private var currentSessionDuration: TimeInterval = 0

    init(
        timerEngine: TimerEngineProtocol,
        settingsStore: SettingsStore,
        panelCoordinator: MiniPanelCoordinating,
        soundEffectPlayer: SoundEffectPlaying,
        notificationSender: SessionNotificationSending
    ) {
        self.timerEngine = timerEngine
        self.settingsStore = settingsStore
        self.panelCoordinator = panelCoordinator
        self.soundEffectPlayer = soundEffectPlayer
        self.notificationSender = notificationSender

        state = .idle
        sessionMode = .timer
        goalInput = ""
        selectedDurationMinutes = 25
        remainingSeconds = 0
        activeGoal = ""
        completionMessage = nil
        finishedAnimationKind = nil
        finishedAnimationReplayID = UUID()
        todayTotalSeconds = 0
        todayCompletedSessionCount = 0

        timerEngine.onTick = { [weak self] remaining in
            guard let self else { return }
            self.remainingSeconds = remaining
        }

        timerEngine.onFinish = { [weak self] in
            guard let self else { return }
            self.handleTimerFinished()
        }

        settingsStore.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        Publishers.CombineLatest(settingsStore.$miniPanelShape, settingsStore.$timerDisplayStyle)
            .sink { [weak self] shape, displayStyle in
                guard let self, self.panelCoordinator.isVisible else { return }
                self.panelCoordinator.show(
                    viewModel: self,
                    shape: self.effectivePanelShape(for: shape, displayStyle: displayStyle)
                )
            }
            .store(in: &cancellables)
    }

    nonisolated deinit {}

    var menuBarSymbolName: String {
        switch state {
        case .running:
            return "hourglass"
        case .paused:
            return "pause.circle"
        case .finished:
            return "checkmark.circle"
        case .idle, .ready:
            return "circle.fill"
        }
    }

    var stateBadgeText: String? {
        switch state {
        case .paused:
            return "Paused"
        case .running:
            return "Running"
        default:
            return nil
        }
    }

    var canStart: Bool {
        switch state {
        case .idle, .ready, .finished:
            return true
        case .running, .paused:
            return false
        }
    }

    var todayTotalTimeLabel: String {
        Self.formatDuration(todayTotalSeconds)
    }

    var menuBarTimeText: String {
        switch sessionMode {
        case .timer:
            switch state {
            case .idle, .ready:
                return Self.formatClock(TimeInterval(selectedDurationMinutes * 60))
            case .running, .paused:
                return Self.formatClock(remainingSeconds)
            case .finished:
                return "00:00"
            }
        case .stopwatch:
            switch state {
            case .idle, .ready:
                return "00:00"
            case .running, .paused, .finished:
                return Self.formatClock(remainingSeconds)
            }
        }
    }

    var timerDisplayStyle: TimerDisplayStyle {
        settingsStore.timerDisplayStyle
    }

    var miniPanelContentOpacity: Double {
        settingsStore.miniPanelTranslucencyEnabled ? settingsStore.miniPanelElementsOpacity : 1.0
    }

    var timerProgress: Double? {
        guard sessionMode == .timer else { return nil }

        switch state {
        case .idle, .ready:
            return 1.0
        case .finished:
            return 0.0
        case .running, .paused:
            guard currentSessionDuration > 0 else { return 1.0 }
            let ratio = remainingSeconds / currentSessionDuration
            return min(max(ratio, 0), 1)
        }
    }

    func enterReady() {
        if state == .idle {
            _ = transition(.enterReady)
        } else if state == .finished {
            dismissFinishedState()
        }
    }

    func startSession() {
        if state == .idle {
            _ = transition(.enterReady)
        } else if state == .finished {
            dismissFinishedState()
        }

        guard transition(.start) else {
            return
        }

        completionMessage = nil
        finishedAnimationKind = nil

        let goal = goalInput.trimmingCharacters(in: .whitespacesAndNewlines)
        activeGoal = goal

        switch sessionMode {
        case .timer:
            currentSessionDuration = TimeInterval(selectedDurationMinutes * 60)
            remainingSeconds = currentSessionDuration
            timerEngine.start(mode: .timer, seconds: currentSessionDuration)
        case .stopwatch:
            currentSessionDuration = 0
            remainingSeconds = 0
            timerEngine.start(mode: .stopwatch, seconds: 0)
        }

        if settingsStore.startSoundEnabled {
            soundEffectPlayer.playStart()
        }

        if settingsStore.autoShowMiniPanelOnStart {
            panelCoordinator.show(viewModel: self, shape: panelShapeForCurrentState)
            isMiniPanelVisible = true
        }
    }

    func pauseSession() {
        guard transition(.pause) else {
            return
        }

        remainingSeconds = timerEngine.pause(mode: sessionMode)
    }

    func resumeSession() {
        guard transition(.resume) else {
            return
        }

        timerEngine.resume(mode: sessionMode, seconds: remainingSeconds)
    }

    func endSession() {
        guard state == .running || state == .paused else {
            return
        }

        guard transition(.end) else {
            return
        }

        timerEngine.stop()
        accumulateElapsed()

        if settingsStore.endSoundEnabled {
            soundEffectPlayer.playEnd()
        }

        completionMessage = nil
        finishedAnimationKind = nil
        remainingSeconds = 0
        activeGoal = ""

        _ = transition(.reset)
        panelCoordinator.hide()
        isMiniPanelVisible = false
    }

    func dismissFinishedState() {
        if transition(.reset) {
            completionMessage = nil
            finishedAnimationKind = nil
            remainingSeconds = 0
            activeGoal = ""
            panelCoordinator.hide()
            isMiniPanelVisible = false
        }
    }

    func showMiniPanel() {
        panelCoordinator.show(viewModel: self, shape: panelShapeForCurrentState)
        isMiniPanelVisible = true
    }

    func hideMiniPanel() {
        panelCoordinator.hide()
        isMiniPanelVisible = false
    }

    private func handleTimerFinished() {
        guard transition(.finish) else {
            return
        }

        finishSession(completed: true)
    }

    private func finishSession(completed: Bool) {
        let wasMiniPanelVisible = panelCoordinator.isVisible || isMiniPanelVisible
        timerEngine.stop()
        accumulateElapsed()

        if completed {
            todayCompletedSessionCount += 1
            completionMessage = "한 세션 완료했습니다."
            finishedAnimationKind = .success
            finishedAnimationReplayID = UUID()
        } else {
            completionMessage = "세션을 종료했습니다."
            finishedAnimationKind = nil
        }

        if settingsStore.endSoundEnabled {
            soundEffectPlayer.playEnd()
        }

        if completed && !wasMiniPanelVisible {
            notificationSender.notifySessionCompleted(goal: activeGoal)
        }

        if wasMiniPanelVisible {
            panelCoordinator.show(viewModel: self, shape: panelShapeForCurrentState)
            isMiniPanelVisible = true
        } else {
            isMiniPanelVisible = false
        }
    }

    private func accumulateElapsed() {
        let elapsed: TimeInterval
        switch sessionMode {
        case .timer:
            elapsed = max(currentSessionDuration - remainingSeconds, 0)
        case .stopwatch:
            elapsed = max(remainingSeconds, 0)
        }

        if elapsed > 0 {
            todayTotalSeconds += elapsed
        }
    }

    @discardableResult
    private func transition(_ event: SessionEvent) -> Bool {
        let didTransition = stateMachine.transition(event)
        if didTransition {
            state = stateMachine.state
        }

        return didTransition
    }

    private static func formatDuration(_ seconds: TimeInterval) -> String {
        let totalSeconds = Int(max(seconds, 0))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        return "\(minutes)m"
    }

    private static func formatClock(_ seconds: TimeInterval) -> String {
        let totalSeconds = Int(max(seconds, 0))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var panelShapeForCurrentState: MiniPanelShape {
        effectivePanelShape(for: settingsStore.miniPanelShape, displayStyle: settingsStore.timerDisplayStyle)
    }

    private func effectivePanelShape(for shape: MiniPanelShape, displayStyle: TimerDisplayStyle) -> MiniPanelShape {
        if state == .finished || displayStyle != .number {
            return .square
        }
        return shape
    }
}
