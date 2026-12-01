import SwiftUI

// The "you are safe" flash: the whole screen brightens to a warm white, stays bright for a moment,
// then fades out again. Starts when `trigger` becomes true. The timing is in Tuning.swift.
struct SafeGlow: View {
    let trigger: Bool

    var body: some View {
        Color.clear
            .overlay {
                RadialGradient(colors: [.white, Color(red: 1.0, green: 0.97, blue: 0.85)],
                               center: .center, startRadius: 50, endRadius: 700)
                    .ignoresSafeArea()
            }
            .keyframeAnimator(initialValue: 0.0, trigger: trigger) { content, opacity in
                content.opacity(opacity)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(0.0, duration: trigger ? Tuning.doorGlowDelay : 0.01)
                    CubicKeyframe(trigger ? 0.96 : 0.0, duration: trigger ? Tuning.doorGlowRise : 0.01)
                    LinearKeyframe(trigger ? 0.96 : 0.0, duration: trigger ? Tuning.doorGlowHold : 0.01)
                    CubicKeyframe(0.0, duration: trigger ? Tuning.doorGlowFall : 0.01)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
