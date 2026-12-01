import SwiftUI

// Shows the screen for the current step.
struct DemoRoot: View {
    @StateObject private var mission = DemoMission()

    var body: some View {
        ZStack {
            screen
            MarbleRewardOverlay(mission: mission)   // the marble effect, above every screen
        }
        .environmentObject(mission)
    }

    @ViewBuilder private var screen: some View {
        switch mission.step {
        case .safety:
            M0SafetyCheck(mission: mission)
        case .findFire, .findSmoke:
            M1FindFire(mission: mission, ar: mission.ar)
        case .shout:
            M2Shout(mission: mission, ar: mission.ar)
        case .low:
            M3StayLow(mission: mission, ar: mission.ar)
        case .success:
            M4Success(mission: mission)
        case .call:
            M5Call(mission: mission)
        }
    }
}
