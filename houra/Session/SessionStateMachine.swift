import Foundation

struct SessionStateMachine {
    private(set) var state: SessionState = .idle

    @discardableResult
    mutating func transition(_ event: SessionEvent) -> Bool {
        guard canTransition(event) else {
            return false
        }

        switch (state, event) {
        case (.idle, .enterReady):
            state = .ready
        case (.ready, .start):
            state = .running
        case (.running, .pause):
            state = .paused
        case (.paused, .resume):
            state = .running
        case (.running, .finish), (.running, .end), (.paused, .finish), (.paused, .end):
            state = .finished
        case (.finished, .reset):
            state = .ready
        case (.ready, .reset):
            state = .idle
        default:
            break
        }

        return true
    }

    func canTransition(_ event: SessionEvent) -> Bool {
        switch (state, event) {
        case (.idle, .enterReady):
            return true
        case (.ready, .start), (.ready, .reset):
            return true
        case (.running, .pause), (.running, .finish), (.running, .end):
            return true
        case (.paused, .resume), (.paused, .finish), (.paused, .end):
            return true
        case (.finished, .reset):
            return true
        default:
            return false
        }
    }
}
