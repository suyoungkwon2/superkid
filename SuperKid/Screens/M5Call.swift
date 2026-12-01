import SwiftUI

// M5 · Call 911 (practice). Figma: page "7.Demo" > section "Acting" > frames 992:9118, 992:9137, 993:32721, 993:32741, 993:32761.
// A practice phone on the left, the question and the words to say on the right. The child speaks (judged by
// loudness, not words), a puzzle piece fills, +1 marble. After 3 questions: "Call complete".
// No real call is ever placed.
struct M5Call: View {
    @ObservedObject var mission: DemoMission

    private var questionIndex: Int? {
        if case .question(let index) = mission.callPhase { return index }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            MissionTopBar(currentStep: 3, marbles: mission.marbles,
                          toast: mission.marbleToast ? "+1 marble" : nil)
                .padding(.top, 32)
                .zIndex(1)   // draw the "+1 marble" tag above the cards below it

            HStack(alignment: .top, spacing: 42) {
                PracticePhone(mode: phoneMode, callStart: mission.callStart,
                              level: mission.speechLevel) { mission.tapCallButton() }

                VStack(alignment: .leading, spacing: 24) {
                    card(height: 139) {
                        VStack(spacing: 6) {
                            Text(headerLabel).font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textSecondary)
                            Text(headerTitle).font(.custom("Nunito-ExtraBold", size: 34)).foregroundStyle(Theme.Colors.textPrimary)
                        }
                    }
                    card(height: 200, alignment: .leading) {
                        VStack(alignment: .leading, spacing: 14) {
                            Text(bodyLabel).font(.custom("Nunito-ExtraBold", size: 22)).foregroundStyle(Theme.Colors.textSecondary)
                            Text(bodyText).font(.custom("Nunito-ExtraBold", size: 36)).foregroundStyle(Theme.Colors.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal, 32)
                    }
                    Text("Your answers").font(.custom("Nunito-ExtraBold", size: 22)).foregroundStyle(Theme.Colors.textSecondary)
                        .padding(.top, 4)
                    AnswerPuzzle(filled: mission.answersDone)

                    Spacer(minLength: 0)
                    if mission.callPhase == .done {
                        HStack { Spacer(); PillButton(title: "Try it for real") { mission.restart() } }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 641)
            }
            .padding(.horizontal, Theme.Layout.edge)
            .padding(.top, 8)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.primarySubtle.ignoresSafeArea())
        .overlay(alignment: .bottomTrailing) {
            MicDebugLabel(audio: mission.audio, goal: Tuning.speechThreshold)
                .padding(.trailing, Theme.Layout.edge).padding(.bottom, 8)
        }
        .ignoresSafeArea()
    }

    // MARK: What each phase shows (texts copied from the Figma frames)

    private var phoneMode: PracticePhone.Mode {
        switch mission.callPhase {
        case .ready: .ready
        case .question: .listening
        case .done: .done
        }
    }

    private var headerLabel: String {
        switch mission.callPhase {
        case .ready: "Practice call"
        case .question(let i): "Question \(i + 1) of 3"
        case .done: "Call complete"
        }
    }

    private var headerTitle: String {
        switch mission.callPhase {
        case .ready: "Before you call"
        case .question(let i): DemoMission.questions[i].question
        case .done: "You told 911 all three things!"
        }
    }

    private var bodyLabel: String {
        switch mission.callPhase {
        case .ready: "No real call will be placed."
        case .question: "Say this out loud:"
        case .done: "You said:"
        }
    }

    private var bodyText: String {
        switch mission.callPhase {
        case .ready: "You’re about to make a practice call. Tap the green button to call 911."
        case .question(let i): DemoMission.questions[i].answer
        case .done: "What · Where · Who"
        }
    }

    private func card<Content: View>(height: CGFloat, alignment: Alignment = .center,
                                     @ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: alignment)
            .frame(height: height)
            .background(Theme.Colors.surface, in: RoundedRectangle(cornerRadius: 36))
    }
}
