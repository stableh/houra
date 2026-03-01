import AppKit

@MainActor
protocol SoundEffectPlaying: AnyObject {
    func playStart()
    func playEnd()
}

@MainActor
final class SoundEffectPlayer: SoundEffectPlaying {
    func playStart() {
        play(named: "Submarine")
    }

    func playEnd() {
        play(named: "Morse")
    }

    private func play(named: String) {
        if let sound = NSSound(named: NSSound.Name(named)) {
            sound.play()
        } else {
            NSSound.beep()
        }
    }
}
