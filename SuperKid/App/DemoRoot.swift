import SwiftUI

// Shows the screen for the current step.
struct DemoRoot: View {
    @StateObject private var mission = DemoMission()

    var body: some View {
        ZStack {
            screen
            MarbleRewardOverlay(mission: mission)   // the marble effect, above every screen
            if Tuning.showSkipButton && mission.step != .call { skipButton }
        }
        .environmentObject(mission)
    }

    // DEVELOPER ONLY: small button on the left edge, jumps to the next step.
    private var skipButton: some View {
        HStack {
            Button { mission.devSkip() } label: {
                VStack(spacing: 2) {
                    Image(systemName: "forward.end.fill")
                    Text("SKIP").font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(Color.red.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
            }
            .padding(.leading, 8)
            Spacer()
        }
    }

    @ViewBuilder private var screen: some View {
        switch mission.step {
        case .safety:
            M0SafetyCheck(mission: mission)
        case .scan:
            A6HomeScan(mission: mission, ar: mission.ar)
        case .scanBuilding:
            A7Building(mission: mission)
        case .scanReady:
            A7Ready(mission: mission)
        case .findFire, .findOutlet, .findSmoke:
            M1FindFire(mission: mission, ar: mission.ar)
        case .shout:
            M2Shout(mission: mission, ar: mission.ar)
        case .low:
            M3StayLow(mission: mission, ar: mission.ar)
        case .levelClear, .badges:
            B3LevelClear(mission: mission)   // one view for both, so the badge can glide from big to small
        case .call:
            M5Call(mission: mission)
        }
    }
}
