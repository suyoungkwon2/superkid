import SwiftUI

// "Your answers": three puzzle pieces (what / where / who). A piece turns blue when that answer is done.
struct AnswerPuzzle: View {
    /// How many pieces are filled, 0...3.
    let filled: Int

    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { index in
                PuzzlePiece()
                    .fill(index < filled ? Theme.Colors.primary : Color.clear)
                    .overlay(PuzzlePiece().stroke(Color(hex: 0x8DA3C2), lineWidth: index < filled ? 0 : 2))
                    .frame(width: 66, height: 48)
                    .animation(.spring(duration: 0.35, bounce: 0.4), value: filled)
            }
        }
        .accessibilityLabel("\(filled) of 3 answers done")
    }
}

// A rounded square with a round bump on its right edge, like a jigsaw piece.
struct PuzzlePiece: Shape {
    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX + 1, y: rect.minY + 1, width: rect.width - 14, height: rect.height - 2)
        var path = Path(roundedRect: body, cornerRadius: 6)
        path.addEllipse(in: CGRect(x: body.maxX - 2, y: rect.midY - 8, width: 14, height: 16))
        return path
    }
}
