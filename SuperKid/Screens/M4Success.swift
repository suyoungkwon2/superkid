import SwiftUI

// M4 · Success. The door opened: the child made it out safely.
// Figma: file "IxD Melanjee Design Workplace", frame 1131:47354. Plain light-blue screen with the top bar
// (three ticks, "4 Call 911"), the teacher's line, and the "Try it for real" button at the bottom right.
// The "+1 marble" tag comes from the marble effect that plays when the door opens.
struct M4Success: View {
    @ObservedObject var mission: DemoMission

    var body: some View {
        VStack(spacing: 0) {
            MissionTopBar(currentStep: 3)
                .padding(.top, 32)

            Spacer(minLength: 0)

            HStack(alignment: .bottom, spacing: 30) {
                TeacherBubble(
                    teacherImage: "teacher_good",
                    text: VoiceLine.m4Outside.text,
                    hugsText: true,
                    replay: { mission.say(.m4Outside) }
                )
                .frame(maxWidth: 767, alignment: .leading)
                Spacer(minLength: 0)
                PillButton(title: "Try it for real") { mission.startCall() }
            }
            .padding(.horizontal, Theme.Layout.edge)
            .padding(.bottom, Theme.Layout.edge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        .ignoresSafeArea()
    }
}
