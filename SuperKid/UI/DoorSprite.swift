import SwiftUI

// The front door picture from Figma (the "3 1" image in frame 992:9361).
// It is drawn on the real door's spot (AR), so the child can find it and walk to it.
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

// The door standing on the AR spot. Same size as a real 2 m door at that distance.
// When `isOpen` is true it swings open around its left edge (the knobs are on the right)
// and the picture of outside shows behind it.
struct DoorSprite: View {
    let hit: ScreenHit
    var isOpen = false

    static func height(at distance: Float) -> CGFloat {
        CGFloat(Tuning.doorSpriteHeightAt1m / Double(max(distance, 0.8)))
    }

    var body: some View {
        let height = Self.height(at: hit.distance)
        let width = height * DoorArt.aspect
        ZStack {
            if isOpen {
                OutsideScene()
                    .frame(width: width * 0.92, height: height * 0.97)
            }
            DoorImage()
                .frame(width: width, height: height)
                .rotation3DEffect(.degrees(isOpen ? -78 : 0), axis: (x: 0, y: 1, z: 0),
                                  anchor: .leading, perspective: 0.45)
        }
        .animation(.easeInOut(duration: Tuning.doorOpenSeconds), value: isOpen)
        .opacity(0.92)
        .position(x: hit.point.x, y: hit.point.y)   // the door's middle is a meter above the floor
        .allowsHitTesting(false)
    }
}
