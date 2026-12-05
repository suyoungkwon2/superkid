import SwiftUI

// M1 · Fire signs, found one at a time: the smoke on the ceiling, the sparking plug, then the flame on the stove.
// Figma: page "7.Demo" > section "Acting" > frames 992:9058, 992:9049, 992:9073 (fire).
// The smoke search has no frame of its own in Figma; it reuses the same circle and the smoke art.
// Order (decided Dec 5): smoke, plug, fire, then M2 shout. The plug art is Figma "Group 148" (file IxD Melanjee Design Workplace).
// The child holds the iPad with both hands and turns around. No touching: when the target stays
// inside the circle for `Tuning.dwellSeconds`, the circle fills and the target counts as found.
struct M1FindFire: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    private var isSmoke: Bool { mission.step == .findSmoke }
    private var isOutlet: Bool { mission.step == .findOutlet }
    private var isFire: Bool { !isSmoke && !isOutlet }

    // "Fires found 1 / 3" under the top bar.
    private var fireCounter: some View {
        let total = Tuning.fireHeights.count
        return HStack(spacing: 10) {   // only drawn when there is more than one flame
            ForEach(0..<total, id: \.self) { i in
                Image(systemName: i < mission.foundFires.count ? "flame.fill" : "flame")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(i < mission.foundFires.count ? Theme.Colors.danger : Theme.Colors.textSecondary)
            }
            Text("Fires found \(mission.foundFires.count) / \(total)")
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.Colors.textPrimary)
        }
        .padding(.horizontal, 20).frame(height: 48)
        .background(Theme.Colors.surface, in: Capsule())
    }

    private var foundLabel: String {
        if isSmoke { return "Smoke found!" }
        if isOutlet { return "Sparks found!" }
        let total = Tuning.fireHeights.count
        return mission.foundFires.count >= total ? "All \(total) fires found!" : "Fire \(mission.foundFires.count) of \(total) found!"
    }

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.35).ignoresSafeArea() } // no camera on the Simulator

            // Simulator only: drag anywhere to move the target (there is no real camera to turn).
            if ar.isSimulated {
                Color.clear.contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                        if isSmoke { ar.simulatedSmokePoint = drag.location }
                        else if isOutlet { ar.simulatedOutletPoint = drag.location }
                        else { ar.simulatedFirePoint = drag.location }
                    })
            }

            // On the iPad the fire and smoke are drawn inside the AR scene (so furniture can hide them).
            // These flat pictures are only for the Simulator, which has no AR scene.
            if ar.isSimulated {
                if isSmoke {
                    if let hit = ar.smokeHit { SmokeSprite(hit: hit) }
                } else if isOutlet {
                    if let hit = ar.outletHit { OutletSprite(hit: hit) }
                } else {
                    ForEach(ar.fireHits.indices, id: \.self) { i in
                        if let hit = ar.fireHits[i] { FireSprite(hit: hit, scale: Double(Tuning.fireHeights[i] / Tuning.fireHeights[0])) }
                    }
                }
            }

            // A check mark on every flame that has been found (they keep burning, but are marked).
            if isFire {
                ForEach(Array(mission.foundFires), id: \.self) { i in
                    if let hit = ar.fireHits[i] {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.Colors.textOnAction, Theme.Colors.primary)
                            .position(x: hit.point.x, y: hit.point.y - 70)
                            .allowsHitTesting(false)
                    }
                }
            }

            TargetRing(
                progress: mission.targetProgress,
                foundLabel: mission.targetFound ? foundLabel : nil,
                tint: isFire ? Theme.Colors.danger : Theme.Colors.primary
            )
            .id(isSmoke ? -1 : isOutlet ? -2 : mission.foundFires.count)   // a fresh circle for each target, so no leftover label carries over

            VStack(spacing: 0) {
                MissionTopBar(currentStep: 0)   // fire and smoke are both step 1, "Fire signs"
                    .padding(.top, 32)   // sits under the iPad status bar, like the Figma frame
                if isFire && Tuning.fireHeights.count > 1 { fireCounter.padding(.top, 12) }
                Spacer()
                HStack {
                    let line: VoiceLine = isSmoke ? .m1FindSmoke : isOutlet ? .m1FindOutlet : .m1FindFire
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
