import SwiftUI

// M4 · Front door. Figma: page "7.Demo" > section "Acting" > frame 992:9361.
// The door picture sits over the real front door. The child taps it and it swings open to the outside.
// The child never really leaves the house: the way out is only a picture on the screen.
struct M4Door: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    private var isOpen: Bool { mission.step == .outside }
    @State private var pulse = false

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.55).ignoresSafeArea() } // no camera on the Simulator

            GeometryReader { geo in
                // Same place and size as in the Figma frame (door 419 x 866 on a 1194 x 834 screen).
                let height = geo.size.height * 866.0 / 834.0
                let width = height * DoorArt.aspect
                let centerX = geo.size.width * 685.0 / 1194.0
                let bottom = geo.size.height * 705.0 / 834.0

                ZStack {
                    // Light spilling onto the floor in front of the door.
                    Ellipse()
                        .fill(RadialGradient(colors: [Color.white.opacity(0.55), .clear],
                                             center: .center, startRadius: 0, endRadius: width * 0.9))
                        .frame(width: width * 1.8, height: 90)
                        .position(x: centerX, y: bottom + 6)

                    // What is outside: bright sky and grass, seen through the open door.
                    OutsideScene()
                        .frame(width: width * 0.92, height: height * 0.97)
                        .position(x: centerX, y: bottom - height / 2)

                    // The door. It swings open around its left edge (the knobs are on the right).
                    Button { mission.openDoor() } label: {
                        DoorImage()
                            .frame(width: width, height: height)
                            .rotation3DEffect(.degrees(isOpen ? -78 : 0), axis: (x: 0, y: 1, z: 0),
                                              anchor: .leading, perspective: 0.45)
                            .scaleEffect(!isOpen && pulse ? 1.015 : 1)   // a gentle "tap me" pulse
                    }
                    .buttonStyle(.plain)
                    .disabled(isOpen)
                    .position(x: centerX, y: bottom - height / 2)
                    .accessibilityLabel("Front door. Tap to open.")
                }
                .animation(.easeInOut(duration: Tuning.doorOpenSeconds), value: isOpen)
            }

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 3, marbles: mission.marbles)
                    .padding(.top, 32)
                Spacer()
                HStack {
                    let line: VoiceLine = isOpen ? .m4Outside : .m4TapDoor
                    TeacherBubble(
                        teacherImage: "teacher_identify",
                        text: line.text,
                        replay: { mission.say(line) }
                    )
                    .frame(maxWidth: 703)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

// A simple picture of outside: sky on top, grass at the bottom, a bright sun glow.
private struct OutsideScene: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(red: 0.62, green: 0.84, blue: 1.0), Color(red: 0.93, green: 0.98, blue: 1.0)],
                           startPoint: .top, endPoint: .bottom)
            Circle().fill(Color.yellow.opacity(0.55)).frame(width: 150, height: 150).blur(radius: 18)
                .offset(x: 50, y: -300)
            Rectangle().fill(Theme.Colors.safe.opacity(0.75)).frame(height: 110)
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}
