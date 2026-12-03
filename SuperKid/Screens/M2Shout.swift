import SwiftUI

// M2 · Shout "Fire!". Figma: page "7.Demo" > section "Acting" > frame 992:9073.
// The child stays where the fire is and shouts at it. The loudness bar shows how loud they are;
// passing the "Goal" mark (a volume check, not word recognition) moves on to the next step.
struct M2Shout: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.35).ignoresSafeArea() } // no camera on the Simulator

            // The fire stays in the world; the solid "Fire found!" ring follows it on screen.
            if ar.isSimulated, let hit = ar.fireHit { FireSprite(hit: hit) }   // on the iPad the fire is in the AR scene
            TargetRing(progress: 1, foundLabel: "Fire found!")
                .position(ar.fireHit?.point ?? ar.viewCenter)

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 1)
                    .padding(.top, 32)
                Spacer()
                HStack(alignment: .bottom, spacing: 8) {
                    Image("teacher_look")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 190, height: 160)
                        .accessibilityHidden(true)
                    ShoutCard(
                        level: mission.shoutLevel,
                        goal: mission.shoutGoal,
                        caption: mission.micMessage ?? "Listening…"
                    )
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Layout.edge)
                .padding(.bottom, Theme.Layout.edge)
            }
        }
        .overlay(alignment: .topTrailing) {
            MicDebugLabel(audio: mission.audio, goal: Tuning.shoutThreshold)
                .padding(.trailing, Theme.Layout.edge).padding(.top, 110)
        }
        .ignoresSafeArea()
    }
}
