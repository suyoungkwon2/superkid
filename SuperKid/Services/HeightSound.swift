import AVFoundation

// Sound effects for the "stay low" step. No sound files are needed: the tones are made in code.
//   warning: a short buzzy beep. The higher the child stands, the higher and faster it beeps (more dangerous).
//   good:    a bright two-note "ding-ding" when the child gets low enough.
//   great:   a three-note rising chime when the child is bent very low (voice mode starts).
@MainActor
final class HeightSound {
    private var players: [AVAudioPlayer] = []   // kept alive until each sound ends
    private var cache: [String: Data] = [:]

    /// `danger` 0...1: 0 = just above "low enough", 1 = standing straight.
    func warning(danger: Double, quieter: Bool = false) {
        let level = min(max(danger, 0), 1)
        let hz = Tuning.warnLowHz + (Tuning.warnHighHz - Tuning.warnLowHz) * level
        // Very high = a double beep, so it feels more urgent.
        let notes: [Note] = level > 0.66
            ? [Note(hz: hz, start: 0, length: 0.09), Note(hz: hz, start: 0.13, length: 0.09)]
            : [Note(hz: hz, start: 0, length: 0.12)]
        play(key: "warn\(Int(hz / 20))-\(notes.count)", notes: notes, buzzy: true, volume: Tuning.sfxVolume * Float(0.6 + 0.4 * level) * (quieter ? Tuning.sfxVolumeWhileTalking : 1))
    }

    func good() {
        play(key: "good", notes: [Note(hz: 784, start: 0, length: 0.18), Note(hz: 1175, start: 0.12, length: 0.35)],
             buzzy: false, volume: Tuning.sfxVolume)
    }

    func great() {
        play(key: "great", notes: [Note(hz: 523, start: 0, length: 0.2), Note(hz: 659, start: 0.12, length: 0.2), Note(hz: 1047, start: 0.24, length: 0.45)],
             buzzy: false, volume: Tuning.sfxVolume)
    }

    func stop() {
        players.forEach { $0.stop() }
        players.removeAll()
    }

    // MARK: Making the sound

    private struct Note { var hz: Double; var start: Double; var length: Double }

    private func play(key: String, notes: [Note], buzzy: Bool, volume: Float) {
        guard Tuning.soundEffects else { return }
        let data = cache[key] ?? render(notes, buzzy: buzzy)
        cache[key] = data
        // Sound effects share the speaker with the teacher's voice (playback, not recording).
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        guard let player = try? AVAudioPlayer(data: data) else { return }
        player.volume = volume
        player.play()
        players.removeAll { !$0.isPlaying }
        players.append(player)
    }

    // Builds a small mono WAV file in memory. `buzzy` adds odd harmonics (a harsher, alarm-like tone);
    // otherwise it is a soft bell that fades out.
    private func render(_ notes: [Note], buzzy: Bool) -> Data {
        let rate = 44_100.0
        let total = (notes.map { $0.start + $0.length }.max() ?? 0.1) + 0.05
        var samples = [Int16](repeating: 0, count: Int(total * rate))
        for note in notes {
            let first = Int(note.start * rate)
            let count = Int(note.length * rate)
            for i in 0..<count where first + i < samples.count {
                let t = Double(i) / rate
                let phase = 2 * Double.pi * note.hz * t
                var wave = sin(phase)
                if buzzy { wave = (sin(phase) + sin(3 * phase) / 3 + sin(5 * phase) / 5) * 0.8 }
                // Envelope: quick fade-in; buzzy beeps stay flat then fade out, bells fade out smoothly.
                let fadeIn = min(1, t / 0.008)
                let progress = t / note.length
                let fadeOut = buzzy ? min(1, (1 - progress) / 0.15) : pow(1 - progress, 2)
                let value = wave * fadeIn * fadeOut * 0.6
                let mixed = Int(samples[first + i]) + Int(value * Double(Int16.max))
                samples[first + i] = Int16(max(min(mixed, Int(Int16.max)), Int(Int16.min)))
            }
        }
        return wavData(samples, rate: Int(rate))
    }

    private func wavData(_ samples: [Int16], rate: Int) -> Data {
        var data = Data()
        func add<T: FixedWidthInteger>(_ value: T) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
        let byteCount = samples.count * 2
        data.append(contentsOf: Array("RIFF".utf8)); add(UInt32(36 + byteCount))
        data.append(contentsOf: Array("WAVEfmt ".utf8)); add(UInt32(16)); add(UInt16(1)); add(UInt16(1))
        add(UInt32(rate)); add(UInt32(rate * 2)); add(UInt16(2)); add(UInt16(16))
        data.append(contentsOf: Array("data".utf8)); add(UInt32(byteCount))
        samples.forEach { add($0) }
        return data
    }
}
