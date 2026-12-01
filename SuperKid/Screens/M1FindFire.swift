import SwiftUI

// M1 · Fire signs: find the fire, then find the smoke on the ceiling.
// Figma: page "7.Demo" > section "Acting" > frames 992:9058, 992:9049, 992:9073 (fire).
// The smoke search has no frame of its own in Figma; it reuses the same circle and the smoke art.
// The child holds the iPad with both hands and turns around. No touching: when the target stays
// inside the circle for `Tuning.dwellSeconds`, the circle fills and the target counts as found.
struct M1FindFire: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    private var isSmoke: Bool { mission.step == .findSmoke }

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.35).ignoresSafeArea() } // no camera on the Simulator

            // Simulator only: drag anywhere to move the target (there is no real camera to turn).
            if ar.isSimulated {
                Color.clear.contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                        if isSmoke { ar.simulatedSmokePoint = drag.location } else { ar.simulatedFirePoint = drag.location }
                    })
            }

            if isSmoke {
                if let hit = ar.smokeHit { smokeSprite(at: hit) }
            } else {
                if let hit = ar.fireHit { fireSprite(at: hit) }
            }

            TargetRing(
                progress: mission.targetProgress,
                foundLabel: mission.targetFound ? (isSmoke ? "Smoke found!" : "Fire found!") : nil,
                tint: isSmoke ? Theme.Colors.primary : Theme.Colors.danger
            )
            .id(isSmoke)   // a fresh circle for each target, so no leftover "Fire found!" fades into the smoke step

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 0, marbles: mission.marbles)   // fire and smoke are both step 1, "Fire signs"
                    .padding(.top, 32)   // sits under the iPad status bar, like the Figma frame
                Spacer()
                HStack {
                    let line: VoiceLine = isSmoke ? .m1FindSmoke : .m1FindFire
                    TeacherBubble(
                        teacherImage: "teacher_identify",
                        text: line.text,
                        replay: { mission.say(line) }
                    )
                    .frame(maxWidth: 823)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
            }
        }
        .ignoresSafeArea()   // everything uses full-screen coordinates, same as the AR view
    }

    // The flame picture, centered on the fire's spot. Smaller when farther away.
    private func fireSprite(at hit: ScreenHit) -> some View {
        let height = min(max(Tuning.fireSpriteHeightAt1m / Double(max(hit.distance, 0.5)),
                             Tuning.fireSpriteMinHeight), Tuning.fireSpriteMaxHeight)
        let width = height * 160.195 / 179   // keep the Figma proportions
        return Image("fire")
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
            .position(x: hit.point.x, y: hit.point.y)   // the middle of the flame is what must reach the circle
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // The smoke cloud on the ceiling, centered on its spot. Smaller when farther away.
    private func smokeSprite(at hit: ScreenHit) -> some View {
        let width = min(max(Tuning.smokeSpriteWidthAt1m / Double(max(hit.distance, 0.5)),
                            Tuning.smokeSpriteMinWidth), Tuning.smokeSpriteMaxWidth)
        let height = width * 509.546 / 1408   // keep the Figma proportions
        return Image("smoke")
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
            // The Figma art is a wide band. Fade its edges so it reads as a cloud, not a cut-out rectangle.
            .mask(EllipticalGradient(colors: [.black, .black, .clear], center: .center,
                                     startRadiusFraction: 0.35, endRadiusFraction: 0.5))
            .opacity(0.9)
            .position(x: hit.point.x, y: hit.point.y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
