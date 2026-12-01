import SwiftUI

// Design tokens copied from the Figma "6. Design System" page (Melanjee v1, "Sky pop").
// Use these names everywhere instead of raw hex values, so a design change is a one-line edit here.
//
// Color rules from the design system:
//   Blue = do something · Pink = praise/rewards · Green = way out/correct · Orange-red = fire/wrong ONLY.

enum Theme {

    // MARK: - Colors (Figma names in comments)
    enum Colors {
        static let primary         = Color(hex: 0x2D7BFF) // color/action/primary
        static let primaryPressed  = Color(hex: 0x1A5FD6) // color/action/primary-pressed
        static let primaryHover    = Color(hex: 0x1F6DF0) // color/action/primary-hover
        static let primarySubtle   = Color(hex: 0xE8F0FF) // color/action/primary-subtle
        static let secondaryHover  = Color(hex: 0xF2F7FF) // color/action/secondary-hover

        static let praise          = Color(hex: 0xFF2E93) // color/praise (badges, marbles, New!)
        static let safe            = Color(hex: 0x00A35C) // color/safe (exit route, door, correct)
        static let safeSubtle      = Color(hex: 0xD9F5E6) // color/safe-subtle
        static let danger          = Color(hex: 0xF2552C) // color/danger (fire and wrong only)
        static let dangerSubtle    = Color(hex: 0xFDE3DA) // color/danger-subtle

        static let canvas          = Color(hex: 0xEEF5FF) // color/bg/canvas
        static let surface         = Color(hex: 0xFFFFFF) // color/bg/surface
        static let border          = Color(hex: 0xD3E3FF) // color/border/default

        static let textPrimary     = Color(hex: 0x1E2A44) // color/text/primary
        static let textSecondary   = Color(hex: 0x6B7A99) // color/text/secondary
        static let textOnAction    = Color(hex: 0xFFFFFF) // color/text/on-action

        static let disabledBg      = Color(hex: 0xE3E8F0) // color/disabled/bg
        static let disabledText    = Color(hex: 0xA0A8B8) // color/disabled/text
        static let disabledEdge    = Color(hex: 0xCFD6E2) // dark edge under a disabled button (from M0 frame)

        static let accent          = Color(hex: 0x4561EE) // action/accent: round Home/Back icon button
    }

    // MARK: - Shapes and sizes (from the M0 frame and component notes)
    enum Layout {
        static let bubbleRadius: CGFloat = 30   // teacher speech bubble
        static let cardRadius: CGFloat = 28     // checklist tile
        static let buttonHeight: CGFloat = 84   // "Height is always 84"
        static let buttonWidth: CGFloat = 300
        static let replayButton: CGFloat = 76
        static let edge: CGFloat = 30           // screen margins
    }

    // MARK: - Type scale
    // Fonts: Baloo 2 (titles) and Nunito (everything else).
    // The font files must be added to the app and listed in Info.plist ("Fonts provided by application").
    // Until they are, SwiftUI quietly falls back to the system font, so nothing crashes.
    enum Fonts {
        static let display    = Font.custom("Baloo2-ExtraBold", size: 56) // Display
        static let title      = Font.custom("Baloo2-ExtraBold", size: 36) // Title
        static let body       = Font.custom("Nunito-Bold",      size: 22) // Body (teacher speech)
        static let bodyStrong = Font.custom("Nunito-Black",     size: 22) // Body strong
        static let label      = Font.custom("Nunito-ExtraBold", size: 18) // Label
        static let button     = Font.custom("Nunito-Black",     size: 26) // Button
        static let caption    = Font.custom("Nunito-Bold",      size: 16) // Caption
    }
}

extension Color {
    /// Build a color from a hex number, e.g. Color(hex: 0x2D7BFF).
    init(hex: UInt32) {
        self.init(
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8)  & 0xFF) / 255,
            blue:  Double(hex         & 0xFF) / 255
        )
    }
}
