import SwiftUI

// A7 · after the home scan. Two screens (Figma file 1hygQarzh0D71Tm6hz2QyY):
//   A7 "Building your home…"   frame 1185:9693  (house fills up, progress bar, fake "processing")
//   A7 "Your home is ready!"   frame 1185:9699  (finished house, dog and bunny pop in, "Let's play")
// The house is drawn from the Figma SVG pieces (Assets: home_build_outline, home_build_fill, home_done_*).
// The "modeling" effect is made in SwiftUI: the wireframe house floats in, the blue fills rise like water
// with a moving wave, then the finished house inflates and the dog and the bunny pop in.
// The processing is only for show (Tuning.buildSeconds); the real scan was already saved.

// MARK: - A7 · Building your home…

struct A7Building: View {
    @ObservedObject var mission: DemoMission
    @State private var start = Date()

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSince(start)
            let p = min(max(t / Tuning.buildSeconds, 0), 1)
            ZStack {
                Color(hex: 0xDEECFF).ignoresSafeArea()
                VStack(spacing: 0) {
                    house(t: t, p: p)
                        .padding(.top, 117)
                    Text("Building your home…")
                        .font(Theme.Fonts.display)
                        .foregroundStyle(Color(hex: 0x212945))
                        .padding(.top, 83)
                    bar(p)
                        .padding(.top, 68)
                    Text("This takes a little while")
                        .font(.custom("Nunito-Bold", size: 22))
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .padding(.top, 36)
                    Spacer(minLength: 0)
                }
            }
        }
        .ignoresSafeArea()
    }

    // The house: the white wireframe floats in, then the blue fills rise inside it with a moving wave.
    private func house(t: Double, p: Double) -> some View {
        let appear = min(t / 0.6, 1)                    // 0...1 over the first 0.6 s
        let rise = p * p * (3 - 2 * p)                  // the water level eases in and out
        return ZStack {
            Image("home_build_fill")
                .resizable()
                .mask(WaveRise(level: rise, phase: t * 3.2).fill(Color.black))
            Image("home_build_outline").resizable()
        }
        .frame(width: 241.5, height: 256.9)
        .scaleEffect(0.82 + 0.18 * appear)
        .opacity(appear)
        .offset(y: sin(t * 2.2) * 3)                    // a gentle float
        .accessibilityHidden(true)
    }

    private func bar(_ p: Double) -> some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.white)
            Capsule().fill(Theme.Colors.primary).frame(width: 840 * p)
        }
        .frame(width: 840, height: 24)
    }
}

// Everything below a wavy line. `level` 0 = nothing, 1 = everything.
private struct WaveRise: Shape {
    var level: Double
    var phase: Double
    func path(in r: CGRect) -> Path {
        var path = Path()
        let top = r.height * (1 - level) - 10 * level   // goes a little above the top at 100% so no gap is left
        let amplitude = 7.0
        path.move(to: CGPoint(x: r.minX, y: r.maxY))
        path.addLine(to: CGPoint(x: r.minX, y: top))
        var x = r.minX
        while x <= r.maxX {
            let y = top + amplitude * sin((x / r.width) * 2 * .pi * 1.5 + phase)
            path.addLine(to: CGPoint(x: x, y: y))
            x += 3
        }
        path.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - A7 · Your home is ready!

struct A7Ready: View {
    @ObservedObject var mission: DemoMission

    @State private var houseIn = false
    @State private var dogIn = false
    @State private var bunnyIn = false
    @State private var textIn = false
    @State private var bottomIn = false

    var body: some View {
        ZStack {
            Color(hex: 0xE7F0FD).ignoresSafeArea()

            VStack(spacing: 0) {
                scene
                    .padding(.top, 94)
                Text("Your home is ready!")
                    .font(Theme.Fonts.display)
                    .foregroundStyle(Color(hex: 0x212945))
                    .padding(.top, 66)
                    .opacity(textIn ? 1 : 0).offset(y: textIn ? 0 : 14)
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.Colors.primary)
                    Text("Your home scan stays on this iPad. It is never uploaded.")
                        .font(.custom("Nunito-Bold", size: 16)).foregroundStyle(Color(hex: 0x3B4561))
                }
                .padding(.top, 14)
                .opacity(textIn ? 1 : 0)
                Spacer(minLength: 0)
                HStack(alignment: .bottom) {
                    TeacherBubble(teacherImage: "teacher_good", text: VoiceLine.scanReady.text, hugsText: true,
                                  replay: { mission.say(.scanReady) })
                        .frame(maxWidth: 640, alignment: .leading)
                    Spacer(minLength: 0)
                    PillButton(title: "Let’s play") { mission.startAfterScan() }
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
                .opacity(bottomIn ? 1 : 0).offset(y: bottomIn ? 0 : 30)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) { houseIn = true }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.45)) { dogIn = true }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.7)) { bunnyIn = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) { textIn = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.9)) { bottomIn = true }
        }
    }

    // House, dog and bunny all share the same 484 x 305 frame (they were cut from one Figma drawing), so they line up.
    private var scene: some View {
        ZStack {
            ZStack {
                Image("home_done_house").resizable()
                Image("home_done_lines").resizable()
            }
            .scaleEffect(houseIn ? 1 : 0.55, anchor: .bottom)   // the house inflates up from its base
            .opacity(houseIn ? 1 : 0)

            Image("home_done_dog").resizable()
                .scaleEffect(dogIn ? 1 : 0.2, anchor: UnitPoint(x: 0.10, y: 0.77))
                .opacity(dogIn ? 1 : 0)
            Image("home_done_bunny").resizable()
                .scaleEffect(bunnyIn ? 1 : 0.2, anchor: UnitPoint(x: 0.89, y: 0.22))
                .rotationEffect(.degrees(bunnyIn ? 0 : -25), anchor: UnitPoint(x: 0.89, y: 0.22))
                .opacity(bunnyIn ? 1 : 0)
        }
        .frame(width: 484.1, height: 305.4)
        .accessibilityHidden(true)
    }
}
