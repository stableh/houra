import AppKit

protocol SoundEffectPlaying: AnyObject {
    func playStart()
    func playEnd()
}

final class SoundEffectPlayer: SoundEffectPlaying {
    private enum Tone: Hashable {
        case start
        case end

        var soundName: String {
            switch self {
            case .start:
                return "Submarine"
            case .end:
                return "Morse"
            }
        }
    }

    private let queue = DispatchQueue(label: "app.houra.sound", qos: .utility)
    private var cachedSounds: [Tone: NSSound] = [:]
    private var isAudioUnavailable = false

    func playStart() {
        play(.start)
    }

    func playEnd() {
        play(.end)
    }

    private func play(_ tone: Tone) {
        queue.async { [weak self] in
            self?.playOnQueue(tone)
        }
    }

    private func playOnQueue(_ tone: Tone) {
        guard !isAudioUnavailable else { return }

        let sound: NSSound
        if let cached = cachedSounds[tone] {
            sound = cached
        } else {
            guard let loaded = NSSound(named: NSSound.Name(tone.soundName)) else {
                return
            }
            cachedSounds[tone] = loaded
            sound = loaded
        }

        sound.stop()
        if !sound.play() {
            isAudioUnavailable = true
            NSLog("[HouraSound] Audio output unavailable. Disabling further sound playback.")
        }
    }
}
