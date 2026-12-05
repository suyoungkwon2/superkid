import SwiftUI

// The flame and smoke pictures that sit on top of the AR camera, on the spot where the
// virtual fire / smoke is. Both get smaller when the object is farther away.

struct FireSprite: View {
    let hit: ScreenHit
    var scale: Double = 1   // flames come in different sizes (Tuning.fireHeights)

    var body: some View {
        let height = min(max(Tuning.fireSpriteHeightAt1m / Double(max(hit.distance, 0.5)),
                             Tuning.fireSpriteMinHeight), Tuning.fireSpriteMaxHeight) * scale
        let width = height * 160.195 / 179   // keep the Figma proportions
        Image("fire")
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
            .position(x: hit.point.x, y: hit.point.y)   // the middle of the flame is what must reach the circle
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

struct SmokeSprite: View {
    let hit: ScreenHit

    var body: some View {
        let width = min(max(Tuning.smokeSpriteWidthAt1m / Double(max(hit.distance, 0.5)),
                            Tuning.smokeSpriteMinWidth), Tuning.smokeSpriteMaxWidth)
        let height = width * 509.546 / 1408   // keep the Figma proportions
        Image("smoke")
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

// The sparking plug (Figma "Group 148", 82 x 154.145): grey smoke puffs and a yellow zap.
struct OutletSprite: View {
    let hit: ScreenHit

    var body: some View {
        let height = min(max(Tuning.outletSpriteHeightAt1m / Double(max(hit.distance, 0.5)),
                             Tuning.outletSpriteMinHeight), Tuning.outletSpriteMaxHeight)
        Image("outlet_smoke")
            .resizable()
            .scaledToFit()
            .frame(width: height * 82 / 154.145, height: height)
            .position(x: hit.point.x, y: hit.point.y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
