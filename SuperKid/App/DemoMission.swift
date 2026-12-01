import SwiftUI

// The new demo flow, following the Figma "Acting" section.
// One step at a time, always in this order. Later steps are added one milestone at a time.
@MainActor
final class DemoMission: ObservableObject {
    enum Step {
        case safety      // M0 Check 4 things
        case findFire    // M1a keep the fire in the circle until it fills
        case findSmoke   // M1b look up and keep the ceiling smoke in the circle until it fills
        case shout       // M2 (next milestone)
    }

    @Published private(set) var step: Step = .safety
    @Published private(set) var checked: Set<Int> = []

    // M1
    @Published private(set) var targetProgress = 0.0   // 0...1, how full the circle is
    @Published private(set) var targetFound = false    // true while the "found!" banner is showing
    @Published private(set) var marbles = 0

    let ar = DemoAR()
    private let voice = TeacherVoice()

    static let safetyCheckCount = 4
    var allChecked: Bool { checked.count == Self.safetyCheckCount }

    init() {
        ar.onFrame = { [weak self] dt in self?.tick(dt) }
        // Developer shortcut: launch with the argument `-startAtFindFire` to skip the safety check.
        if CommandLine.arguments.contains("-startAtFindFire") {
            checked = Set(0..<Self.safetyCheckCount)
            confirmSafety()
        }
    }

    func say(_ line: VoiceLine) { voice.say(line) }

    // MARK: M0

    func toggleCheck(_ index: Int) {
        if checked.contains(index) { checked.remove(index) } else { checked.insert(index) }
    }

    func confirmSafety() {
        guard allChecked else { return }
        targetProgress = 0
        targetFound = false
        step = .findFire
        ar.start()
        say(.m1FindFire)
    }

    // There is no Home screen yet, so Back just clears the ticks and stops the voice.
    func goBack() {
        voice.stop()
        checked.removeAll()
    }

    // MARK: M1

    // Runs about 30 times a second while the AR camera is on.
    private func tick(_ dt: Double) {
        let target: ScreenHit?
        switch step {
        case .findFire:  target = ar.fireHit
        case .findSmoke: target = ar.smokeHit
        default: return
        }
        guard !targetFound else { return }
        let inside = target.map { hit in
            hypot(hit.point.x - ar.viewCenter.x, hit.point.y - ar.viewCenter.y) <= Tuning.ringRadius
        } ?? false
        // Fills in `dwellSeconds`, empties a bit faster, so a quick glance does not count.
        let change = inside ? dt / Tuning.dwellSeconds : -dt / Tuning.dwellSeconds * Tuning.dwellDrainSpeed
        targetProgress = min(max(targetProgress + change, 0), 1)
        if targetProgress >= 1 { targetWasFound() }
    }

    // Shows the "found!" banner for a moment, then moves on: fire -> smoke -> shout.
    private func targetWasFound() {
        targetFound = true
        let wasFire = step == .findFire
        say(wasFire ? .m1FireFound : .m1SmokeFound)
        Task {
            try? await Task.sleep(for: .seconds(Tuning.foundBannerSeconds))
            targetProgress = 0
            targetFound = false
            if wasFire {
                step = .findSmoke
                say(.m1FindSmoke)
            } else {
                step = .shout
            }
        }
    }
}
