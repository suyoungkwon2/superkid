import AVFoundation

// Plays the teacher's voice. Uses a recorded file from the app bundle when there is one,
// otherwise reads the text with the iPad's built-in voice (en-US).
@MainActor
final class TeacherVoice {
    private var player: AVAudioPlayer?
    private let synthesizer = AVSpeechSynthesizer()
    private var pendingSpeech: Task<Void, Never>?
    private var isScheduling = false   // true during the short wait before speaking

    /// True while the teacher is talking. The microphone ignores sound during this time.
    var isBusy: Bool { isScheduling || (player?.isPlaying ?? false) || synthesizer.isSpeaking }

    func say(_ line: VoiceLine) {
        stop()
        // The shout step switches the audio session to recording; switch back to playback for talking.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        // Files in Resources/Voice end up at the top of the app bundle.
        for ext in ["m4a", "wav", "mp3"] {
            if let url = Bundle.main.url(forResource: line.rawValue, withExtension: ext),
               let newPlayer = try? AVAudioPlayer(contentsOf: url) {
                player = newPlayer
                newPlayer.play()
                return
            }
        }
        let utterance = AVSpeechUtterance(string: line.text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.45
        utterance.volume = 1.0
        // A speak() right after stopSpeaking() is sometimes dropped by iOS, so wait a moment.
        pendingSpeech?.cancel()
        isScheduling = true
        pendingSpeech = Task {
            try? await Task.sleep(for: .milliseconds(120))
            guard !Task.isCancelled else { return }
            isScheduling = false
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        pendingSpeech?.cancel()
        isScheduling = false
        player?.stop()
        synthesizer.stopSpeaking(at: .immediate)
    }
}
