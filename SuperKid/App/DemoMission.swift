import SwiftUI

// The new demo flow, following the Figma "Acting" section.
// One step at a time, always in this order. Later steps are added one milestone at a time.
@MainActor
final class DemoMission: ObservableObject {
    enum Step {
        case safety      // M0 Check 4 things
        case findFire    // M1 put the fire in the circle for 2 s  (next milestone)
    }

    @Published private(set) var step: Step = .safety
    @Published private(set) var checked: Set<Int> = []

    private let voice = TeacherVoice()

    static let safetyCheckCount = 4
    var allChecked: Bool { checked.count == Self.safetyCheckCount }

    func say(_ line: VoiceLine) { voice.say(line) }

    func toggleCheck(_ index: Int) {
        if checked.contains(index) { checked.remove(index) } else { checked.insert(index) }
    }

    func confirmSafety() {
        guard allChecked else { return }
        step = .findFire
    }

    // There is no Home screen yet, so Back just clears the ticks and stops the voice.
    func goBack() {
        voice.stop()
        checked.removeAll()
    }
}
