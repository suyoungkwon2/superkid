import SwiftUI

// M3 · Stay low & go. Figma: page "7.Demo" > section "Acting" > frames 992:9288 (standing) and 992:9156 (low).
// Smoke fills the top of the screen. The lower the child holds the tablet, the higher the smoke floats.
// The child walks (low) toward the front door, guided by the green arrow. Close to the door
// (Tuning.doorOpenRange) it swings open, then the success screen (M4) appears.
struct M3StayLow: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    /// 1 when standing (smoke hangs down), 0 when crouching (smoke up). Glides smoothly in between.
    private var cover: Double {
        let t = min(max((ar.heightDrop - Tuning.smokeStandingDrop) / (Tuning.lowDrop - Tuning.smokeStandingDrop), 0), 1)
        return 1 - t * t * (3 - 2 * t)   // smoothstep: eases in and out
    }

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.55).ignoresSafeArea() } // no camera on the Simulator

            // On the iPad the door is drawn inside the AR scene (so furniture can hide it). This flat one is for the Simulator.
            if ar.isSimulated, let hit = ar.doorHit { DoorSprite(hit: hit, isOpen: mission.doorOpened) }
            if !mission.doorOpened { DoorGuide(hit: ar.doorHit, angle: ar.doorAngle) }
            SmokeBand(cover: cover)

            // Voice mode: the child is crawling and not looking, so the screen goes dark and calm.
            if mission.voiceMode {
                Color.black.opacity(0.78).ignoresSafeArea().transition(.opacity)
                VStack(spacing: 16) {
                    Image(systemName: "ear.fill").font(.system(size: 96))
                    Text("Listen to the teacher").font(Theme.Fonts.title)
                }
                .foregroundStyle(.white)
                .transition(.opacity)
            }

            if mission.lowBriefing { briefing }   // under the top bar and the teacher's bubble

            HStack {
                Spacer()
                HeightGauge(drop: ar.heightDrop, isLow: mission.isLow)
                    .padding(.trailing, 30)
            }

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 2)
                    .padding(.top, 32)
                Spacer()
                if ar.isSimulated { simulatorControls }
                HStack {
                    let line = mission.lowLine
                    let isPraise = line == .m3GreatJob || line == .m3LowEnough || line == .m3AlmostThere
                    TeacherBubble(
                        teacherImage: isPraise ? "teacher_good" : "teacher_try",
                        text: line.text,
                        replay: { mission.say(line) }
                    )
                    .frame(maxWidth: 800)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
            }

        }
        .animation(.easeInOut(duration: 0.4), value: mission.voiceMode)
        .ignoresSafeArea()
    }

    // Shown before the walk starts: hold the iPad with one hand, so the other hand is free to crawl.
    private var briefing: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 24) {
                HStack(spacing: 28) {
                    Image(systemName: "ipad.landscape").font(.system(size: 90))
                    Image(systemName: "hand.raised.fill").font(.system(size: 90))
                }
                .foregroundStyle(Theme.Colors.primary)
                Text("Hold the iPad with ONE hand")
                    .font(Theme.Fonts.title)
                Text("Use your other hand to crawl!")
                    .font(Theme.Fonts.bodyStrong)
                PillButton(title: "Got it") { mission.startWalking() }
                    .padding(.top, 8)
            }
            .foregroundStyle(Theme.Colors.textPrimary)
            .padding(.horizontal, 60)
            .padding(.vertical, 44)
            .background(Theme.Colors.surface, in: RoundedRectangle(cornerRadius: Theme.Layout.bubbleRadius))
            .padding(.bottom, 150)   // keeps clear of the teacher's bubble at the bottom
        }
    }

    // Simulator only: there is no tablet to lower, so sliders stand in for it.
    private var simulatorControls: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Simulator: how low (m)").font(Theme.Fonts.caption)
            Slider(value: $ar.simulatedDrop, in: 0...0.6)
            Text("Simulator: distance to door (m)").font(Theme.Fonts.caption)
            Slider(value: $ar.simulatedDoorDistance, in: 0...3)
        }
        .padding(12)
        .frame(width: 360)
        .background(.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 16))
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.trailing, 130)
    }
}
