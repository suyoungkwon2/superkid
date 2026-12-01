import SwiftUI

// M4 · Success. The door opened: the child made it out safely.
// Not in Figma yet; built from the design system (canvas background, white cards, green = safe/way out,
// teacher bubble, main blue button) and the Figma exit door picture.
struct M4Success: View {
    @ObservedObject var mission: DemoMission
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            MissionTopBar(currentStep: 3, marbles: mission.marbles)
                .padding(.top, 32)

            Spacer(minLength: 0)

            HStack(spacing: 64) {
                // The open exit door, on a soft green glow ("way out" = green).
                ZStack {
                    Circle()
                        .fill(Theme.Colors.safeSubtle)
                        .frame(width: 420, height: 420)
                    ExitDoorView(isOpen: true)
                        .frame(height: 520)
                }
                .frame(width: 440)
                .scaleEffect(appeared ? 1 : 0.85)
                .opacity(appeared ? 1 : 0)

                VStack(alignment: .leading, spacing: 18) {
                    // Green check badge.
                    Image(systemName: "checkmark")
                        .font(.system(size: 44, weight: .black))
                        .foregroundStyle(Theme.Colors.textOnAction)
                        .frame(width: 96, height: 96)
                        .background(Theme.Colors.safe, in: Circle())
                        .scaleEffect(appeared ? 1 : 0.3)

                    Text("You made it out!")
                        .font(Theme.Fonts.display)
                        .foregroundStyle(Theme.Colors.textPrimary)
                    Text("You stayed low and found the way out.")
                        .font(Theme.Fonts.bodyStrong)
                        .foregroundStyle(Theme.Colors.textPrimary)
                    Text("You are safe outside. Never go back in.")
                        .font(Theme.Fonts.bodyStrong)
                        .foregroundStyle(Theme.Colors.safe)
                }
                .frame(maxWidth: 520, alignment: .leading)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
            }
            .padding(.horizontal, Theme.Layout.edge)

            Spacer(minLength: 0)

            TeacherBubble(
                teacherImage: "teacher_good",
                text: VoiceLine.m4Outside.text,
                replay: { mission.say(.m4Outside) }
            ) {
                PillButton(title: "Call 911") { mission.startCall() }
            }
            .padding(.horizontal, Theme.Layout.edge)
            .padding(.bottom, Theme.Layout.edge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        .ignoresSafeArea()
        .onAppear { withAnimation(.spring(duration: 0.6, bounce: 0.3)) { appeared = true } }
    }
}
