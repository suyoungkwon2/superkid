import SwiftUI

// The smoke that hangs from the ceiling in M3. It follows the child's height:
// standing up -> it hangs low (over half the screen); crouching -> it floats up out of the way.
// The change glides (the height is already smoothed, and we animate on top), plus a slow drift
// so the smoke feels alive.
struct SmokeBand: View {
    /// 0 = child is crouching (smoke up), 1 = child is standing (smoke down).
    let cover: Double

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width * 1408.0 / 1194.0              // the Figma art is a bit wider than the screen
            let artHeight = width * 509.546 / 1408.0
            let bottom = geo.size.height * (Tuning.smokeBottomLow + (Tuning.smokeBottomStanding - Tuning.smokeBottomLow) * cover)
            // The smoke is pinned to the top of the screen: when it hangs low, the picture is stretched taller
            // (never shorter than the bottom edge plus a margin for the drift), so no gap opens above it.
            let height = max(artHeight, bottom + 60)
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Image("smoke")
                    .resizable()
                    .frame(width: width, height: height)
                    .position(x: geo.size.width / 2 + CGFloat(sin(t * 0.35)) * 14,
                              y: bottom - height / 2 + CGFloat(sin(t * 0.8)) * 6)   // slow sideways and up-down drift
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
