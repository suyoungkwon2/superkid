import SwiftUI

// The front door picture from Figma (the "3 1" image in frame 992:9361).
// In M3 it is drawn on the real door's spot (AR), so the child can find it. In M4 it is drawn big on screen.
enum DoorArt {
    /// Width / height of the door picture.
    static let aspect: CGFloat = 669.0 / 1383.0
}

struct DoorImage: View {
    var body: some View {
        Image("door")
            .resizable()
            .aspectRatio(DoorArt.aspect, contentMode: .fit)
            .accessibilityHidden(true)
    }
}

// The door standing on the AR spot (M3). Same size as a real 2 m door at that distance.
struct DoorSprite: View {
    let hit: ScreenHit

    static func height(at distance: Float) -> CGFloat {
        CGFloat(Tuning.doorSpriteHeightAt1m / Double(max(distance, 0.8)))
    }

    var body: some View {
        let height = Self.height(at: hit.distance)
        DoorImage()
            .frame(height: height)
            .opacity(0.92)
            .position(x: hit.point.x, y: hit.point.y)   // the door's middle is a meter above the floor
            .allowsHitTesting(false)
    }
}
