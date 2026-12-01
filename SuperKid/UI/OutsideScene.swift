import SwiftUI

// A simple picture of outside, seen through the open door: sky on top, grass at the bottom, a bright sun glow.
// (Not in Figma yet. Replace with the designers' picture when it exists.)
struct OutsideScene: View {
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [Color(red: 0.62, green: 0.84, blue: 1.0), Color(red: 0.93, green: 0.98, blue: 1.0)],
                               startPoint: .top, endPoint: .bottom)
                Circle().fill(Color.yellow.opacity(0.55))
                    .frame(width: geo.size.width * 0.35, height: geo.size.width * 0.35)
                    .blur(radius: 18)
                    .offset(x: geo.size.width * 0.12, y: -geo.size.height * 0.35)
                Rectangle().fill(Theme.Colors.safe.opacity(0.75)).frame(height: geo.size.height * 0.13)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}
