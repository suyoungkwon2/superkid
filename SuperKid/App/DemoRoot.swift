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
            M2Shout(mission: mission, ar: mission.ar)
        case .low:
            // Placeholder until the M3 milestone.
            Text("Next: M3 Stay low & go")
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        }
    }
}
