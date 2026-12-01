import SwiftUI

// The circle in the middle of the AR screen. The child moves the iPad so the fire (or smoke)
// sits inside it. While it stays inside, a colored ring fills up. When full, it turns solid
// and shows a label such as "Fire found!".
struct TargetRing: View {
    /// 0 = empty, 1 = full.
    let progress: Double
    /// Label shown above the ring once the target is found (nil = not found yet).
    let foundLabel: String?
    /// Fire uses the danger color (orange-red). Smoke uses blue, because orange-red is for fire and mistakes only.
    var tint: Color = Theme.Colors.danger

    private var diameter: CGFloat { CGFloat(Tuning.ringRadius * 2) }

    var body: some View {
        ZStack {
            if foundLabel != nil {
                Circle().fill(tint.opacity(0.15))
                Circle().stroke(tint, lineWidth: 10)
            } else {
                // Searching: soft shade, white dashed ring, small dot in the middle.
                Circle().fill(Color.black.opacity(0.15))
                Circle().stroke(Color.white, style: StrokeStyle(lineWidth: 6, dash: [28, 18]))
                Circle().fill(Color.white).frame(width: 14, height: 14)
                // The filling ring (starts at the top, goes clockwise).
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
        }
        .frame(width: diameter, height: diameter)
        .overlay(alignment: .top) {
            if let foundLabel {
                Text(foundLabel)
                    .font(.custom("Nunito-Black", size: 28))
                    .foregroundStyle(Theme.Colors.textOnAction)
                    .padding(.horizontal, 32)
                    .frame(height: 70)
                    .background(tint, in: Capsule())
                    .offset(y: -35)   // sits on the top edge of the ring
            }
        }
        .animation(.easeOut(duration: 0.12), value: progress)
        .animation(.spring(duration: 0.3), value: foundLabel)
        .accessibilityHidden(true)
    }
}
