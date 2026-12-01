import SwiftUI

// "Your answers": three puzzle pieces (what / where / who). A piece turns blue when that answer is done.
// Shape, colors and size are copied from Figma (frames 992:9125 empty and 993:32800 filled, 66 x 48).
struct AnswerPuzzle: View {
    /// How many pieces are filled, 0...3.
    let filled: Int

    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { index in
                let isFilled = index < filled
                ZStack {
                    PuzzlePiece().fill(isFilled ? Theme.Colors.primary : Color(hex: 0xEBF1FA))
                    PuzzlePiece().stroke(Color(hex: 0x8EA7C3), lineWidth: 2).opacity(isFilled ? 0 : 1)
                }
                .frame(width: 66, height: 48)
                .scaleEffect(isFilled ? 1 : 0.96)
                .animation(.spring(duration: 0.35, bounce: 0.4), value: isFilled)
            }
        }
        .accessibilityLabel("\(filled) of 3 answers done")
    }
}

// The Figma jigsaw piece: a rounded rectangle with a round bump on its right edge.
// The numbers are the path from the Figma file, drawn on a 66 x 48 canvas and scaled to fit.
struct PuzzlePiece: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 66, sy = rect.height / 48
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy) }
        var path = Path()
        path.move(to: p(5, 2))
        path.addLine(to: p(48, 2))
        path.addCurve(to: p(52, 6), control1: p(50.667, 2), control2: p(52, 3.333))
        path.addLine(to: p(52, 16))
        path.addCurve(to: p(52, 32), control1: p(65, 10), control2: p(69, 38))   // the bump
        path.addLine(to: p(52, 42))
        path.addCurve(to: p(48, 46), control1: p(52, 44.667), control2: p(50.667, 46))
        path.addLine(to: p(5, 46))
        path.addCurve(to: p(2, 42), control1: p(3, 46), control2: p(2, 44.667))
        path.addLine(to: p(2, 6))
        path.addCurve(to: p(5, 2), control1: p(2, 3.333), control2: p(3, 2))
        path.closeSubpath()
        return path
    }
}
