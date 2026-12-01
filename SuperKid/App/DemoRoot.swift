import SwiftUI

// Shows the screen for the current step.
struct DemoRoot: View {
    @StateObject private var mission = DemoMission()

    var body: some View {
        switch mission.step {
        case .safety:
            M0SafetyCheck(mission: mission)
        case .findFire:
            // Placeholder until the M1 milestone.
            Text("Next: M1 Find the fire")
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        }
    }
}
