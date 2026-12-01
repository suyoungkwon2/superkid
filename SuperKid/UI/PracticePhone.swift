import SwiftUI

// The practice phone on the left of M5 (Figma "Practice phone", 398 x 641).
// A dark phone with the 911 operator. It is only a picture: no real call is ever placed.
struct PracticePhone: View {
    enum Mode { case ready, listening, done }

    let mode: Mode
    /// When the practice call started (for the 00:12 timer). nil before the call.
    let callStart: Date?
    /// How loud the child is right now, 0...1 (moves the green sound bars).
    let level: Double
    let onCall: () -> Void

    private let lightBlue = Color(hex: 0xA9D8F5)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 56).fill(Color(hex: 0x18253F))
            RoundedRectangle(cornerRadius: 50).fill(Color(hex: 0x1E1E1E)).padding(7)

            // Speaker slot at the top.
            Capsule().fill(Color(hex: 0x15223B)).frame(width: 76, height: 11).offset(y: -300)

            VStack(spacing: 0) {
                timerText
                    .font(.custom("Nunito-ExtraBold", size: 18))
                    .foregroundStyle(lightBlue)
                    .padding(.top, 44)

                Image("operator")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                    .padding(.top, 28)
                Text("911")
                    .font(.custom("Nunito-Black", size: 56))
                    .foregroundStyle(.white)
                    .padding(.top, 4)

                Spacer()

                // Middle of the phone: what is happening right now.
                Group {
                    switch mode {
                    case .ready: Color.clear.frame(height: 40)
                    case .listening:
                        HStack(spacing: 14) {
                            Text("Listening…").font(.custom("Nunito-Black", size: 22)).foregroundStyle(.white)
                            SoundBars(level: level)
                        }
                    case .done:
                        Text("Help is on the way!").font(.custom("Nunito-Black", size: 22)).foregroundStyle(.white)
                    }
                }
                Spacer()

                // The green call button (only while waiting to start the call).
                Button(action: onCall) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(.white)
                        .frame(width: 80, height: 80)
                        .background(Color(hex: 0x69D26B), in: Circle())
                }
                .opacity(mode == .ready ? 1 : 0)
                .disabled(mode != .ready)
                .accessibilityLabel("Call 911 (practice)")

                Capsule().fill(.white).frame(width: 124, height: 5).padding(.top, 28).padding(.bottom, 20)
            }
        }
        .frame(width: 398, height: 641)
    }

    // "Practice call" before the call, "Practice call · 00:12" while it runs.
    @ViewBuilder private var timerText: some View {
        if let callStart {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let seconds = max(0, Int(context.date.timeIntervalSince(callStart)))
                Text(String(format: "Practice call · %02d:%02d", seconds / 60, seconds % 60))
            }
        } else {
            Text("Practice call")
        }
    }
}

// Green bars that dance with the child's voice.
struct SoundBars: View {
    let level: Double
    private let base: [CGFloat] = [14, 28, 42, 24, 48, 32, 18, 36, 20]

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: 6) {
                ForEach(0..<base.count, id: \.self) { i in
                    let wobble = 0.12 * sin(t * 6 + Double(i))
                    let scale = min(1, 0.4 + 0.6 * level + wobble * (0.3 + level))
                    Capsule().fill(Theme.Colors.safe)
                        .frame(width: 6, height: max(8, base[i] * CGFloat(scale)))
                }
            }
            .frame(height: 48)
        }
    }
}
