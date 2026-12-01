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
            M3StayLow(mission: mission, ar: mission.ar)
        case .door:
            // Placeholder until the M4 milestone.
            Text("Next: M4 Tap the door")
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        }
    }
}
