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
            // Touching the door opens it too (same as walking up to it).
            Color.clear.contentShape(Rectangle()).ignoresSafeArea()
                .gesture(SpatialTapGesture().onEnded { tap in
                    guard let hit = ar.doorHit else { return }
                    let h = DoorSprite.height(at: hit.distance)
                    // The tap counts if it lands in the doorway (a box around the door spot).
                    if abs(tap.location.x - hit.point.x) < h * 0.25 && abs(tap.location.y - hit.point.y) < h * 0.45 {
                        mission.touchDoor()
                    }
                })
            if !mission.doorOpened { DoorGuide(hit: ar.doorHit, angle: ar.doorAngle) }
            SmokeBand(cover: cover)

            // Voice mode: the child is crawling and not looking, so the screen goes dark and calm.
            // Figma frames 1103:2500 / 1103:2659: dark screen 78%, ear icon, "Listen to the teacher".
            if mission.voiceMode {
                Color.black.opacity(0.78).ignoresSafeArea().transition(.opacity)
                VStack(spacing: 16) {
                    EarIcon()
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
                        teacherImage: mission.lowBriefing ? "teacher_look" : isPraise ? "teacher_good" : "teacher_try",
                        text: line.text,
                        hugsText: true,
                        replay: { mission.say(line) }
                    )
                    .frame(maxWidth: 827, alignment: .leading)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
            }

        }
        .animation(.easeInOut(duration: 0.4), value: mission.voiceMode)
        .ignoresSafeArea()
    }

    // Shown before the walk starts: "2 ways to stay low" (Figma frame 1123:2810).
    // Way 1 = look at the screen and hold the iPad. Way 2 = tuck the iPad in and listen (voice mode).
    private var briefing: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 23) {
                VStack(spacing: 4) {
                    Text("2 ways to stay low").font(Theme.Fonts.title)
                    Text("Choose either one!").font(Theme.Fonts.bodyStrong)
                }
                HStack(spacing: 16) {
                    wayTile(chip: "WAY 1", image: "way_look_hold", imageSize: CGSize(width: 147.76, height: 160), label: "Look & hold")
                    wayTile(chip: "WAY 2", image: "way_sound_tuck", imageSize: CGSize(width: 214, height: 143), label: "Sound & tuck")
                }
                PillButton(title: "Got it", compact: true) { mission.startWalking() }
            }
            .foregroundStyle(Theme.Colors.textPrimary)
            .padding(.top, 30).padding(.bottom, 36).padding(.horizontal, 44)
            .frame(width: 659)
            .background(Theme.Colors.surface, in: RoundedRectangle(cornerRadius: 32))
            .offset(y: -15.6)   // Figma puts the card a little above the middle, clear of the bubble at the bottom
        }
    }

    private func wayTile(chip: String, image: String, imageSize: CGSize, label: String) -> some View {
        VStack(spacing: 8) {
            Text(chip)
                .font(.custom("Nunito-Black", size: 16))
                .foregroundStyle(.white)
                .padding(.horizontal, 14).padding(.vertical, 4)
                .background(Color(hex: 0x2F7BF6), in: RoundedRectangle(cornerRadius: 14))   // Figma: chip blue
            Image(image)
                .resizable().scaledToFit()
                .frame(width: imageSize.width, height: imageSize.height)
                .frame(width: 240, height: 160, alignment: .bottom)
                .accessibilityHidden(true)
            Text(label).font(.custom("Nunito-Black", size: 20))
        }
        .padding(.top, 14).padding(.bottom, 16).padding(.horizontal, 16)
        .background(Color(hex: 0xEAF2FF), in: RoundedRectangle(cornerRadius: 24))   // Figma: tile light blue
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

// The ear icon of the voice mode (Figma "Icon_Ear", 98 x 98): a white circle with a blue ear.
struct EarIcon: View {
    var body: some View {
        ZStack {
            Image("ear_circle").resizable().frame(width: 98, height: 98)
            // The ear picture is 42.48 x 58.80; Figma puts its middle at (51.35, 47.3) inside the circle.
            Image("ear_glyph").resizable().frame(width: 42.48, height: 58.80)
                .position(x: 51.35, y: 47.3)
        }
        .frame(width: 98, height: 98)
        .accessibilityHidden(true)
    }
}
