import SwiftUI

// The main button from the design system. Always 84 tall.
// Enabled = blue with a darker edge underneath. Disabled = gray ("step not finished yet").
// Disabled buttons stay visible; they are never hidden.
struct PillButton: View {
    let title: String
    var isEnabled = true
    /// The usual button is 300 x 84. The "Got it" button inside a card is smaller (Figma: 235 x 66, text 20).
    var compact = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(compact ? .custom("Nunito-Black", size: 20) : Theme.Fonts.button)
                .foregroundStyle(isEnabled ? Theme.Colors.textOnAction : Theme.Colors.disabledText)
                .frame(width: compact ? 235 : Theme.Layout.buttonWidth, height: compact ? 66 : Theme.Layout.buttonHeight)
        }
        .buttonStyle(PillButtonStyle(isEnabled: isEnabled))
        .disabled(!isEnabled)
    }
}

private struct PillButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        let face = isEnabled
            ? (configuration.isPressed ? Theme.Colors.primaryPressed : Theme.Colors.primary)
            : Theme.Colors.disabledBg
        let edge = isEnabled ? Theme.Colors.primaryPressed : Theme.Colors.disabledEdge
        return configuration.label
            .background(Capsule().fill(face))
            .shadow(color: edge, radius: 0, x: 0, y: configuration.isPressed ? 1 : 4)
            .offset(y: configuration.isPressed ? 3 : 0) // button sinks when the finger is down
    }
}
