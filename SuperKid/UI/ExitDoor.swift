import SwiftUI

// The exit door from Figma (frame "Exit door", 1023:54229).
// Figma only has the OPEN door (brown door swung open, glowing EXIT sign). The CLOSED door is drawn
// here in code in the same style (same colors, same size, same doorway), and it swings open into the Figma picture.
//
// All numbers below are in "design points": the picture is 373 wide and 795.7 tall,
// the EXIT sign sits on top, the doorway (2 meters tall in real life) is 331 x 606.3.
enum ExitDoorArt {
    static let width: CGFloat = 373
    static let height: CGFloat = 795.7
    /// The doorway is 606.3 tall and stands for a 2 m door.
    static let doorwayHeight: CGFloat = 606.3
    /// Distance from the top of the picture to the middle of the doorway.
    static let doorwayCenterY: CGFloat = 445.2
    static var aspect: CGFloat { width / height }
}

struct ExitDoorView: View {
    var isOpen = false

    private let leafBrown = LinearGradient(colors: [Color(hex: 0x7F5232), Color(hex: 0x9A653B)],
                                           startPoint: .leading, endPoint: .trailing)

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / ExitDoorArt.width
            canvas
                .frame(width: ExitDoorArt.width, height: ExitDoorArt.height, alignment: .topLeading)
                .scaleEffect(s, anchor: .topLeading)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .aspectRatio(ExitDoorArt.aspect, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var canvas: some View {
        ZStack(alignment: .topLeading) {
            // The doorway: wall frame, with warm light inside once the door is open.
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(hex: 0xE8DFD0))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(hex: 0xD6C9B2), lineWidth: 2))
                .frame(width: 331, height: 606.3)
                .offset(y: 142)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: 0xF9E4AE))
                .frame(width: 303, height: 580)
                .offset(x: 14, y: 155)
                .opacity(isOpen ? 1 : 0)
                .animation(.easeIn(duration: 0.3).delay(0.2), value: isOpen)

            // The closed door: it swings open around its left edge, then the Figma picture takes over.
            closedLeaf
                .frame(width: 303, height: 576)
                .rotation3DEffect(.degrees(isOpen ? -62 : 0), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.5)
                .opacity(isOpen ? 0 : 1)
                .offset(x: 14, y: 157)
                .animation(.easeInOut(duration: Tuning.doorOpenSeconds * 0.7), value: isOpen)

            // The open door (the picture from Figma). It sits 79.2 below the top, under the sign.
            Image("door_open")
                .resizable()
                .frame(width: 373, height: 716.5)
                .offset(y: 79.2)
                .opacity(isOpen ? 1 : 0)
                .animation(.easeOut(duration: 0.35).delay(Tuning.doorOpenSeconds * 0.55), value: isOpen)

            // The glowing EXIT sign.
            Image("exit_sign")
                .resizable()
                .frame(width: 331, height: 97.8)
                .shadow(color: Color(hex: 0x3DE851).opacity(0.7), radius: 14)
        }
    }

    // The closed door seen straight on: brown leaf, two sunken panels, a gold knob.
    private var closedLeaf: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 3).fill(leafBrown)
            RoundedRectangle(cornerRadius: 3).fill(Color(hex: 0x7A4E30)).frame(width: 251, height: 269).offset(x: 26, y: 18)
            RoundedRectangle(cornerRadius: 3).fill(Color(hex: 0x7A4E30)).frame(width: 251, height: 262).offset(x: 26, y: 295)
            Circle().fill(Color(hex: 0xF2C14E)).frame(width: 25, height: 25)
                .overlay(Circle().fill(Color.white.opacity(0.8)).frame(width: 6, height: 6).offset(x: -4, y: -4))
                .offset(x: 262, y: 276)
        }
    }
}

// The door standing on its AR spot. A real door is 2 m tall, so the doorway is drawn 2 m tall at that distance.
struct DoorSprite: View {
    let hit: ScreenHit
    var isOpen = false

    /// Height of the whole picture (sign included) on screen for a door `distance` meters away.
    static func height(at distance: Float) -> CGFloat {
        let doorway = CGFloat(Tuning.doorSpriteHeightAt1m / Double(max(distance, 0.8)))
        return doorway * ExitDoorArt.height / ExitDoorArt.doorwayHeight
    }

    var body: some View {
        let height = Self.height(at: hit.distance)
        ExitDoorView(isOpen: isOpen)
            .frame(height: height)
            .opacity(0.95)
            // Put the middle of the doorway (1 m above the floor) on the AR spot.
            .position(x: hit.point.x,
                      y: hit.point.y + height * (0.5 - ExitDoorArt.doorwayCenterY / ExitDoorArt.height))
            .allowsHitTesting(false)
    }
}
