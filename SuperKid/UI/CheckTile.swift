import SwiftUI

// One card in the M0 safety checklist: picture, sentence, and a round check circle at the top-right.
// Tap the card to tick it. (The Figma file only shows the empty circle; the ticked look is
// our choice: green = correct, with a white check mark.)
struct CheckTile: View {
    let imageName: String
    let title: String
    let isChecked: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            VStack(spacing: 16) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                Text(title)
                    .font(Theme.Fonts.bodyStrong)
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .frame(width: 360, height: 210)
            .background(Theme.Colors.surface, in: RoundedRectangle(cornerRadius: Theme.Layout.cardRadius))
            .overlay(alignment: .topTrailing) {
                ZStack {
                    Circle().fill(isChecked ? Theme.Colors.safe : Theme.Colors.surface)
                    Circle().stroke(isChecked ? Theme.Colors.safe : Theme.Colors.border, lineWidth: 3)
                    if isChecked {
                        Image(systemName: "checkmark")
                            .font(.system(size: 20, weight: .black))
                            .foregroundStyle(Theme.Colors.textOnAction)
                    }
                }
                .frame(width: 40, height: 40)
                .padding(18)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChecked ? .isSelected : [])
    }
}
