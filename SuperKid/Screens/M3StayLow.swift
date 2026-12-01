import SwiftUI

// M3 · Stay low & go. Figma: page "7.Demo" > section "Acting" > frames 992:9288 (standing) and 992:9156 (low).
// Smoke fills the top of the screen. The lower the child holds the tablet, the higher the smoke floats.
// The child walks (low) toward the front door, guided by the green arrow. Close to the door
// (Tuning.doorOpenRange) it swings open, the screen glows bright ("you are safe"), then fades back.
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

            if let hit = ar.doorHit { DoorSprite(hit: hit, isOpen: mission.doorOpened) }   // the door, drawn where the real door is
            if !mission.doorOpened { DoorGuide(hit: ar.doorHit, angle: ar.doorAngle) }
            SmokeBand(cover: cover)

            HStack {
                Spacer()
                HeightGauge(drop: ar.heightDrop, isLow: mission.isLow)
                    .padding(.trailing, 30)
            }

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 2, marbles: mission.marbles)
                    .padding(.top, 32)
                Spacer()
                if ar.isSimulated { simulatorControls }
                HStack {
                    let line: VoiceLine = mission.doorOpened ? .m4Outside : (mission.isLow ? .m3GreatJob : .m3StayLow)
                    TeacherBubble(
                        teacherImage: mission.isLow ? "teacher_good" : "teacher_try",
                        text: line.text,
                        replay: { mission.say(line) }
                    )
                    .frame(maxWidth: 800)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
            }

            SafeGlow(trigger: mission.doorOpened)   // the door opened: bright flash, then back to normal
        }
        .ignoresSafeArea()
    }

    // Simulator only: there is no tablet to lower, so sliders stand in for it.
    private var simulatorControls: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Simulator: how low (m)").font(Theme.Fonts.caption)
            Slider(value: $ar.simulatedDrop, in: 0...0.5)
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
