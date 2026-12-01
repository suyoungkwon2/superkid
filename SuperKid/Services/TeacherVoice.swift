import AVFoundation

// Plays the teacher's voice. Uses a recorded file from the app bundle when there is one,
// otherwise reads the text with the iPad's built-in voice (en-US).
@MainActor
final class TeacherVoice {
    private var player: AVAudioPlayer?
    private let synthesizer = AVSpeechSynthesizer()

    func say(_ line: VoiceLine) {
        stop()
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
        synthesizer.speak(utterance)
    }

    func stop() {
        player?.stop()
        synthesizer.stopSpeaking(at: .immediate)
    }
}
