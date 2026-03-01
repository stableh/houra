import Foundation

enum SessionState: Equatable {
    case idle
    case ready
    case running
    case paused
    case finished
}

enum SessionMode: String, CaseIterable, Equatable, Identifiable {
    case timer
    case stopwatch

    var id: String { rawValue }

    var title: String {
        switch self {
        case .timer:
            return "Timer"
        case .stopwatch:
            return "Stopwatch"
        }
    }
}

enum SessionEvent {
    case enterReady
    case start
    case pause
    case resume
    case finish
    case end
    case reset
}
