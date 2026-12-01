import SwiftUI
import AVFoundation

// The "you got a marble!" effect, shown on top of every screen.
// 1) a big marble pops up in the middle of the screen with a burst of sparkles,
// 2) it flies in an arc up to the marble counter (top right),
// 3) the counter bounces, a ring flashes, the number goes up, and a pink "+1 marble" tag shows for a moment.
// The timings and where it starts are in Tuning.swift. Triggered by DemoMission.awardMarble().
struct MarbleRewardOverlay: View {
    @ObservedObject var mission: DemoMission
    @State private var flights: [Int] = []
    @State private var tagVisible = false
    private let sound = MarbleSound()

    var body: some View {
        GeometryReader { geo in
            // Where the counter is (top bar: 30 from the right edge, counter 146 wide, bar starts 32 from the top).
            let target = CGPoint(x: geo.size.width - 30 - 73, y: 32 + 46)
            let start = CGPoint(x: geo.size.width / 2, y: geo.size.height * 0.42)
            ZStack {
                ForEach(flights, id: \.self) { id in
                    MarbleFlight(start: start, target: target) {
                        flights.removeAll { $0 == id }
                    } onArrive: {
                        showTag()
                    } onPop: {
                        sound.play()
                    }
                }
                if tagVisible {
                    Text("+1 marble")
                        .font(.custom("Baloo2-ExtraBold", size: 24))
                        .foregroundStyle(Theme.Colors.textOnAction)
                        .fixedSize()
                        .padding(.horizontal, 22)
                        .frame(height: 40)
                        .background(Theme.Colors.praise, in: Capsule())
                        .position(x: target.x, y: target.y + 62)
                        .transition(.scale(scale: 0.4).combined(with: .opacity))
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onChange(of: mission.rewardTicket) { _, ticket in
            flights.append(ticket)
        }
    }

    private func showTag() {
        withAnimation(.spring(duration: 0.35, bounce: 0.5)) { tagVisible = true }
        Task {
            try? await Task.sleep(for: .seconds(Tuning.marbleTagSeconds))
            withAnimation(.easeIn(duration: 0.25)) { tagVisible = false }
        }
    }
}

// One marble's trip: pop, sparkle, fly to the counter.
private struct MarbleFlight: View {
    let start: CGPoint
    let target: CGPoint
    let onDone: () -> Void
    let onArrive: () -> Void
    let onPop: () -> Void

    @State private var x: CGFloat = 0
    @State private var y: CGFloat = 0
    @State private var scale: CGFloat = 0.1
    @State private var opacity: Double = 0
    @State private var burst = false
    @State private var shine: CGFloat = 0
    private let sparkleColors: [Color] = [Theme.Colors.praise, Color(hex: 0xFFC800), .white, Theme.Colors.primary]

    var body: some View {
        ZStack {
            // Burst of sparkles around the marble when it pops up.
            ForEach(0..<10, id: \.self) { i in
                let angle = Double(i) / 10 * 2 * .pi
                Image(systemName: i % 2 == 0 ? "sparkle" : "star.fill")
                    .font(.system(size: i % 2 == 0 ? 30 : 18, weight: .bold))
                    .foregroundStyle(sparkleColors[i % sparkleColors.count])
                    .offset(x: burst ? cos(angle) * 120 : 0, y: burst ? sin(angle) * 120 : 0)
                    .scaleEffect(burst ? 1 : 0.2)
                    .opacity(burst ? 0 : 1)
                    .position(x: start.x, y: start.y)
                    .opacity(opacity > 0 ? 1 : 0)
            }
            Image("marble")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .shadow(color: Theme.Colors.praise.opacity(0.55), radius: 14 * shine)
                .scaleEffect(scale)
                .opacity(opacity)
                .position(x: x, y: y)
        }
        .onAppear {
            x = start.x; y = start.y
            onPop()
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            // 1) pop up
            withAnimation(.spring(duration: 0.4, bounce: 0.55)) { scale = 1.5; opacity = 1; shine = 1 }
            withAnimation(.easeOut(duration: 0.7)) { burst = true }
            // 2) fly to the counter: x speeds up, y slows down, so the path is an arc
            Task {
                try? await Task.sleep(for: .seconds(0.55))
                withAnimation(.easeIn(duration: Tuning.marbleFlightSeconds - 0.55)) { x = target.x; scale = 0.62 }
                withAnimation(.easeOut(duration: Tuning.marbleFlightSeconds - 0.55)) { y = target.y }
                try? await Task.sleep(for: .seconds(Tuning.marbleFlightSeconds - 0.55))
                // 3) arrive
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onArrive()
                withAnimation(.easeOut(duration: 0.18)) { opacity = 0; scale = 0.3 }
                try? await Task.sleep(for: .seconds(0.3))
                onDone()
            }
        }
    }
}

// Plays a short sound when a marble pops, if you add a file called "marble_pop" (.wav, .m4a or .mp3)
// to the app. No file = silent.
@MainActor
private final class MarbleSound {
    private var player: AVAudioPlayer?
    init() {
        for ext in ["wav", "m4a", "mp3"] {
            if let url = Bundle.main.url(forResource: "marble_pop", withExtension: ext) {
                player = try? AVAudioPlayer(contentsOf: url)
                player?.prepareToPlay()
                break
            }
        }
    }
    func play() { player?.currentTime = 0; player?.play() }
}
