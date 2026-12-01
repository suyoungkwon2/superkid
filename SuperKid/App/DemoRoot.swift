import SwiftUI

// Shows the screen for the current step.
struct DemoRoot: View {
    @StateObject private var mission = DemoMission()

    var body: some View {
        switch mission.step {
        case .safety:
            M0SafetyCheck(mission: mission)
        case .findFire, .findSmoke:
            M1FindFire(mission: mission, ar: mission.ar)
        case .shout:
            // Placeholder until the M2 milestone.
            Text("Next: M2 Shout “Fire!”")
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        }
    }
}
