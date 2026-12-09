import SwiftUI

// Shows the screen for the current step.
struct DemoRoot: View {
    @StateObject private var mission = DemoMission()

    /// Every screen is designed for the 11-inch iPad in landscape (Figma frames are 1194 x 834 points).
    static let designSize = CGSize(width: 1194, height: 834)

    var body: some View {
        // Fit the design to any iPad: the whole app is laid out at the 11-inch size and then scaled up evenly.
        // On the 12.9-inch iPad (1366 x 1024) that is 1.14x, and the extra height (1194 x 895 after scaling)
        // goes into the gaps between things. On the 11-inch iPad nothing changes (scale 1).
        GeometryReader { outer in
            let insets = outer.safeAreaInsets   // the status bar and home bar areas, kept clear as before
            GeometryReader { geo in
                let scale = min(geo.size.width / Self.designSize.width, geo.size.height / Self.designSize.height)
                ZStack {
                    screen
                    MarbleRewardOverlay(mission: mission)   // the marble effect, above every screen
                    if Tuning.showSkipButton && mission.step != .call { skipButton }
                }
                .safeAreaPadding(EdgeInsets(top: insets.top / scale, leading: insets.leading / scale,
                                            bottom: insets.bottom / scale, trailing: insets.trailing / scale))
                .frame(width: geo.size.width / scale, height: geo.size.height / scale)
                .scaleEffect(scale)
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .ignoresSafeArea()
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
