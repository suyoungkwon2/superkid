import SwiftUI

// M0 · Safety check. Figma: page "7.Demo" > section "Acting" > frame 992:9044.
// The child (with a grown-up) ticks four boxes, then taps "I'm ready".
struct M0SafetyCheck: View {
    @ObservedObject var mission: DemoMission

    private let tiles: [(image: String, title: String)] = [
        ("check_floor", "The floor is clear"),
        ("check_walk", "I have room to walk"),
        ("check_stove", "No real fire or stove is on"),
        ("check_adult", "A grown-up is nearby"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Top bar: back button on the left, title in the middle.
            ZStack {
                Text("Check 4 things")
                    .font(Theme.Fonts.display)
                    .foregroundStyle(Theme.Colors.textPrimary)
                HStack {
                    RoundIconButton(systemName: "chevron.left", label: "Back") { mission.goBack() }
                    Spacer()
                }
            }
            .padding(.horizontal, Theme.Layout.edge)
            .padding(.top, 16)

            Spacer(minLength: 0)

            // 2 x 2 grid of check cards.
            Grid(horizontalSpacing: 24, verticalSpacing: 24) {
                GridRow { tile(0); tile(1) }
                GridRow { tile(2); tile(3) }
            }

            Spacer(minLength: 0)

            TeacherBubble(
                teacherImage: "teacher_look",
                text: VoiceLine.m0Intro.text,
                replay: { mission.say(.m0Intro) }
            ) {
                PillButton(title: "I’m ready", isEnabled: mission.allChecked) { mission.confirmSafety() }
            }
            .padding(.horizontal, Theme.Layout.edge)
            .padding(.bottom, Theme.Layout.edge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        .onAppear { mission.say(.m0Intro) }
    }

    private func tile(_ index: Int) -> some View {
        CheckTile(
            imageName: tiles[index].image,
            title: tiles[index].title,
            isChecked: mission.checked.contains(index)
        ) { mission.toggleCheck(index) }
    }
}

// The round blue Back / Home button (60 x 60) from the top bar.
struct RoundIconButton: View {
    let systemName: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 26, weight: .black))
                .foregroundStyle(Theme.Colors.textOnAction)
                .frame(width: 60, height: 60)
                .background(Theme.Colors.accent, in: Circle())
        }
        .accessibilityLabel(label)
    }
}
