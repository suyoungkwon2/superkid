import SwiftUI

// A small developer line: "mic -42 dB   goal -38 dB". It turns green while the voice is loud enough.
// Shown only when Tuning.showMicDebug is true.
struct MicDebugLabel: View {
    @ObservedObject var audio: MissionAudio
    let goal: Double

    var body: some View {
        if Tuning.showMicDebug {
            let level = audio.level
            Text(audio.isListening
                 ? String(format: "mic %.0f dB   goal %.0f dB", level, goal)
                 : "mic off (waiting)")
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundStyle(audio.isListening && level >= goal ? Theme.Colors.safe : Theme.Colors.textSecondary)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Color.white.opacity(0.85), in: Capsule())
                .allowsHitTesting(false)
        }
    }
}
