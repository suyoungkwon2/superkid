import SwiftUI

// The bar across the top of every AR screen (Figma "Top bar · Mission · Step N").
// Left: Home. Middle: four step markers. Right: marble counter. No background.
struct MissionTopBar: View {
    /// Which step is active, 0 to 3. Earlier steps show a check mark.
    let currentStep: Int
    @EnvironmentObject private var mission: DemoMission
    @State private var askingHome = false

    var body: some View {
        HStack(spacing: 12) {
            // Home = the safety check screen (after the scan). It asks first, so a child cannot tap it by accident.
            // The home scan is kept, so the game can start again right away.
            Button { askingHome = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 20, weight: .bold))
                    Text("Home")
                        .font(.custom("Nunito-ExtraBold", size: 17))
                }
                .foregroundStyle(Theme.Colors.textPrimary)
                .padding(.horizontal, 20)
                .frame(height: 64)
                .background(Theme.Colors.surface, in: Capsule())
            }
            .alert("Go back home?", isPresented: $askingHome) {
                Button("Keep playing", role: .cancel) {}
                Button("Go home") { mission.restart() }
            } message: {
                Text("The game will start again from the safety check.")
            }
            Spacer().frame(width: 8)
            StepTracker(current: currentStep)
            Spacer()
            MarbleCounter()
        }
        .padding(.horizontal, Theme.Layout.edge)
        .frame(height: 92)
    }
}

struct StepTracker: View {
    let current: Int
    static let names = ["Fire signs", "Shout", "Stay low & go", "Call 911"]

    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<Self.names.count, id: \.self) { index in
                if index == current {
                    activeStep(index)
                } else if index < current {
                    doneStep
                } else {
                    futureStep(index)
                }
            }
        }
    }

    // Current step: blue pill with the number and the name.
    private func activeStep(_ index: Int) -> some View {
        HStack(spacing: 8) {
            Text("\(index + 1)")
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.Colors.primary)
                .frame(width: 32, height: 32)
                .background(Theme.Colors.surface, in: Circle())
            Text(Self.names[index])
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.Colors.textOnAction)
        }
        .padding(.leading, 10)
        .padding(.trailing, 20)
        .frame(height: 52)
        .background(Theme.Colors.primary, in: Capsule())
    }

    // Finished step: light-blue circle with a check mark.
    private var doneStep: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 20, weight: .black))
            .foregroundStyle(Theme.Colors.primary)
            .frame(width: 52, height: 52)
            .background(Theme.Colors.primarySubtle, in: Circle())
            .overlay(Circle().stroke(Theme.Colors.border, lineWidth: 3))
    }

    // Steps still to come: white circle with a faded number.
    private func futureStep(_ index: Int) -> some View {
        Text("\(index + 1)")
            .font(Theme.Fonts.label)
            .foregroundStyle(Theme.Colors.textPrimary.opacity(0.45))
            .frame(width: 52, height: 52)
            .background(Theme.Colors.surface, in: Circle())
            .overlay(Circle().stroke(Theme.Colors.border, lineWidth: 3))
    }
}

// The marble counter. When a marble lands on it, it bounces and a ring flashes around it.
struct MarbleCounter: View {
    @EnvironmentObject private var mission: DemoMission

    private struct Bounce { var scale = 1.0; var ring = 0.0 }

    var body: some View {
        HStack(spacing: 10) {
            Image("marble")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .padding(.leading, 6)
            Text("\(mission.marbles)")
                .font(.custom("Nunito-ExtraBold", size: 28))
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(minWidth: 40, alignment: .leading)
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.3), value: mission.marbles)
        }
        .padding(.leading, 4)
        .padding(.trailing, 20)
        .frame(height: 64)
        .background(Theme.Colors.surface, in: Capsule())
        .keyframeAnimator(initialValue: Bounce(), trigger: mission.marbleBump) { content, value in
            content
                // The ring only exists while it is growing (ring goes 0 -> 1), and is invisible at rest.
                .overlay(Capsule().stroke(Theme.Colors.praise, lineWidth: 5)
                    .scaleEffect(1 + 0.35 * value.ring).opacity(value.ring > 0 ? 1 - value.ring : 0))
                .scaleEffect(value.scale)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                CubicKeyframe(1.28, duration: 0.12)
                SpringKeyframe(1.0, duration: 0.4, spring: .bouncy)
            }
            KeyframeTrack(\.ring) {
                LinearKeyframe(0.0, duration: 0.01)
                CubicKeyframe(1.0, duration: 0.5)
            }
        }
        .contentShape(Capsule())
        // Hidden button for the presenter: press and hold the marble counter to go back to the start of the game.
        .onLongPressGesture(minimumDuration: Tuning.resetHoldSeconds) { mission.restart() }
        .accessibilityLabel("\(mission.marbles) marbles")
    }
}
