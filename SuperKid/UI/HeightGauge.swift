import SwiftUI

// The tall tube on the right of M3. The child's picture slides down as the tablet gets lower.
// Gray = too high, green zone at the bottom = low enough. Layout read from Figma (Height gauge, 72 x 400).
struct HeightGauge: View {
    /// Meters the tablet has dropped below standing height (Tuning.lowDrop = "low enough").
    let drop: Double
    let isLow: Bool

    private let trackHeight: CGFloat = 400
    private let zoneHeight: CGFloat = 132      // the green part at the bottom
    private let standingCenter: CGFloat = 98   // avatar center when standing straight (from the top of the tube)
    private let lowCenter: CGFloat = 335       // avatar center at `gaugeFullDrop`

    private var avatarCenter: CGFloat {
        let fraction = min(max(drop / Tuning.gaugeFullDrop, 0), 1.08)
        return standingCenter + CGFloat(fraction) * (lowCenter - standingCenter)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // The tube.
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.45))
                .frame(width: 44, height: trackHeight)
                .offset(x: 14)
            // Green "low enough" zone with a dashed line on top of it.
            UnevenRoundedRectangle(bottomLeadingRadius: 22, bottomTrailingRadius: 22)
                .fill(Theme.Colors.safe)
                .frame(width: 44, height: zoneHeight)
                .offset(x: 14, y: trackHeight - zoneHeight)
            Path { path in
                path.move(to: CGPoint(x: 14, y: trackHeight - zoneHeight))
                path.addLine(to: CGPoint(x: 58, y: trackHeight - zoneHeight))
            }
            .stroke(Color.white, style: StrokeStyle(lineWidth: 3, dash: [5, 4]))

            // Down arrows under the picture while the child is still too high.
            if !isLow {
                Image(systemName: "chevron.down.2")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .frame(width: 72)
                    .offset(y: avatarCenter + 36)
            }

            AvatarBadge(isLow: isLow)
                .offset(x: 4, y: avatarCenter - 32)
        }
        .frame(width: 72, height: trackHeight, alignment: .topLeading)
        .animation(.easeOut(duration: 0.15), value: avatarCenter)
        .animation(.easeOut(duration: 0.2), value: isLow)
        .accessibilityLabel(isLow ? "You are low enough" : "Get lower")
    }
}

// The child's character in a round badge: worried (red ring) while too high, cheering (green ring) when low.
struct AvatarBadge: View {
    let isLow: Bool

    var body: some View {
        ZStack {
            Circle().fill(Theme.Colors.surface)
            Image(isLow ? "char_cheer" : "char_worried")
                .resizable()
                .scaledToFit()
                .frame(width: isLow ? 84 : 76, height: isLow ? 115 : 105)
                .offset(x: isLow ? -4 : 0, y: isLow ? 26.5 : 23.5)   // positions from the Figma frames
        }
        .frame(width: 64, height: 64)
        .clipShape(Circle())
        .overlay(Circle().stroke(isLow ? Theme.Colors.safe : Theme.Colors.danger, lineWidth: 3))
    }
}
