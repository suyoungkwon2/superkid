import SwiftUI

// A green guide to the front door ("exit route in green" in the design rules).
// When the door is in view, a bobbing arrow floats over it. When it is not, an arrow at the
// edge of the screen shows which way to turn.
struct DoorGuide: View {
    let hit: ScreenHit?
    /// Which way to turn: negative = left, positive = right, radians.
    let angle: Double

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { timeline in
                let bob = CGFloat(sin(timeline.date.timeIntervalSinceReferenceDate * 3)) * 8
                if let hit, geo.frame(in: .local).insetBy(dx: 40, dy: 120).contains(hit.point) {
                    // Floats just above the top of the door picture (but never off the top of the screen).
                    let doorTop = hit.point.y - DoorSprite.height(at: hit.distance) / 2
                    arrow("arrowtriangle.down.fill", size: 64)
                        .position(x: hit.point.x, y: max(doorTop - 44, 130) + bob)
                } else {
                    let turnsRight = angle >= 0
                    arrow(turnsRight ? "arrow.right.circle.fill" : "arrow.left.circle.fill", size: 72)
                        .position(x: turnsRight ? geo.size.width - 150 : 70, y: geo.size.height * 0.45)
                        .offset(x: turnsRight ? bob : -bob)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func arrow(_ symbol: String, size: CGFloat) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size))
            .foregroundStyle(Theme.Colors.safe, Color.white)
            .shadow(color: .black.opacity(0.3), radius: 4)
    }
}
