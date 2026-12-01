import SwiftUI

// The white card at the bottom of M2: "Shout “Fire!”" with a loudness bar and a "Goal" mark.
// Layout read from the Figma frame 992:9073.
struct ShoutCard: View {
    /// How loud the child is right now, 0...1.
    let level: Double
    /// Where the "Goal" mark sits on the bar, 0...1.
    let goal: Double
    /// Small text under the bar, e.g. "Listening…".
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Shout “Fire!”")
                .font(Theme.Fonts.bodyStrong)
                .foregroundStyle(Theme.Colors.textPrimary)

            // The bar: gray track, blue fill, and a thin dark line at the goal.
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.Colors.disabledBg)
                    Capsule().fill(Theme.Colors.primary)
                        .frame(width: max(geo.size.height, geo.size.width * level))
                        .opacity(level > 0.01 ? 1 : 0)
                    Rectangle().fill(Theme.Colors.textPrimary)
                        .frame(width: 3, height: 26)
                        .offset(x: geo.size.width * goal - 1.5)
                }
                .animation(.easeOut(duration: 0.08), value: level)
            }
            .frame(height: 16)

            // Caption on the left, "Goal" centered under the mark.
            GeometryReader { geo in
                Text(caption)
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .position(x: textWidth(caption) / 2, y: 10)
                Text("Goal")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .position(x: geo.size.width * goal, y: 10)
            }
            .frame(height: 20)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(width: 393)
        .background(Theme.Colors.surface, in: RoundedRectangle(cornerRadius: Theme.Layout.bubbleRadius))
    }

    // Rough width of the caption so it can be placed at the left edge inside a GeometryReader.
    private func textWidth(_ text: String) -> CGFloat { CGFloat(text.count) * 8.5 }
}
