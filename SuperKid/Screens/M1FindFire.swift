import SwiftUI

// M1 · Find the fire. Figma: page "7.Demo" > section "Acting" > frames 992:9058, 992:9049, 992:9073.
// The child holds the iPad with both hands and turns around. No touching: when the fire stays
// inside the circle for 2 seconds, the circle fills and the fire counts as found.
struct M1FindFire: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.35).ignoresSafeArea() } // no camera on the Simulator

            // Simulator only: drag anywhere to move the fire (there is no real camera to turn).
            if ar.isSimulated {
                Color.clear.contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { ar.simulatedFirePoint = $0.location })
            }

            if let hit = ar.fireHit { fireSprite(at: hit) }

            TargetRing(progress: mission.targetProgress, foundLabel: mission.fireFound ? "Fire found!" : nil)

            VStack(spacing: 0) {
                MissionTopBar(currentStep: mission.fireFound ? 1 : 0, marbles: mission.marbles)
                    .padding(.top, 32)   // sits under the iPad status bar, like the Figma frame
                Spacer()
                HStack {
                    TeacherBubble(
                        teacherImage: "teacher_identify",
                        text: VoiceLine.m1FindFire.text,
                        replay: { mission.say(.m1FindFire) }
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
}
