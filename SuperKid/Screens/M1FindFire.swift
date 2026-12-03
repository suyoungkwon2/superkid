import SwiftUI

// M1 · Fire signs: find the smoke on the ceiling first, then find the fire.
// Figma: page "7.Demo" > section "Acting" > frames 992:9058, 992:9049, 992:9073 (fire).
// The smoke search has no frame of its own in Figma; it reuses the same circle and the smoke art.
// Order (decided Dec 1): smoke first, then fire, then M2 shout.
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

            // On the iPad the fire and smoke are drawn inside the AR scene (so furniture can hide them).
            // These flat pictures are only for the Simulator, which has no AR scene.
            if ar.isSimulated {
                if isSmoke {
                    if let hit = ar.smokeHit { SmokeSprite(hit: hit) }
                } else {
                    if let hit = ar.fireHit { FireSprite(hit: hit) }
                }
            }

            TargetRing(
                progress: mission.targetProgress,
                foundLabel: mission.targetFound ? (isSmoke ? "Smoke found!" : "Fire found!") : nil,
                tint: isSmoke ? Theme.Colors.primary : Theme.Colors.danger
            )
            .id(isSmoke)   // a fresh circle for each target, so no leftover "Fire found!" fades into the smoke step

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 0)   // fire and smoke are both step 1, "Fire signs"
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
}
