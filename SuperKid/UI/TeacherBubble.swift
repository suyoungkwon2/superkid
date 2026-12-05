import SwiftUI

// Teacher at the bottom-left with a white speech bubble and a replay-voice button.
// Used on every child screen. `trailing` is where the screen's main button goes (M0 uses it).
struct TeacherBubble<Trailing: View>: View {
    let teacherImage: String
    let text: String
    let replay: () -> Void
    /// true = the bubble is only as wide as its text (up to the width the screen gives it), like the M3 and M4 frames.
    var hugsText = false
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .bottom, spacing: 30) {
            HStack(alignment: .bottom, spacing: 8) {
                Image(teacherImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 190, height: 160)
                    .accessibilityHidden(true)

                HStack(spacing: 20) {
                    Text(text)
                        .font(Theme.Fonts.bodyStrong)
                        .foregroundStyle(Theme.Colors.textPrimary)
                        .lineSpacing(4)
                        .frame(maxWidth: hugsText ? nil : .infinity, alignment: .leading)
                    ReplayVoiceButton(action: replay)
                }
                .padding(.leading, 24)
                .padding(.trailing, 20)
                .padding(.vertical, 15)
                .background(Theme.Colors.surface, in: RoundedRectangle(cornerRadius: Theme.Layout.bubbleRadius))
            }
            trailing()
        }
    }
}

extension TeacherBubble where Trailing == EmptyView {
    init(teacherImage: String, text: String, hugsText: Bool = false, replay: @escaping () -> Void) {
        self.init(teacherImage: teacherImage, text: text, replay: replay, hugsText: hugsText) { EmptyView() }
    }
}

// Round speaker button: replays the teacher line.
struct ReplayVoiceButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 30))
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(width: Theme.Layout.replayButton, height: Theme.Layout.replayButton)
                .background(Theme.Colors.surface, in: Circle())
                .overlay(Circle().stroke(Theme.Colors.border, lineWidth: 3))
        }
        .accessibilityLabel("Hear it again")
    }
}
