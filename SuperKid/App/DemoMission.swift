import SwiftUI
import simd

// The new demo flow, following the Figma "Acting" section.
// One step at a time, always in this order. Later steps are added one milestone at a time.
@MainActor
final class DemoMission: ObservableObject {
    enum Step {
        case safety      // M0 Check 4 things
        case scan        // A6 home scan: point at the front door, then at the stove, hold still
        case scanBuilding // A7 "Building your home…" (the house is modeled, for show)
        case scanReady   // A7 "Your home is ready!" then "Let's play"
        case findSmoke   // M1a look up and keep the ceiling smoke in the circle until it fills
        case findOutlet  // M1b the plug with weak smoke and sparks
        case findFire    // M1c keep the fire on the stove in the circle until it fills
        case shout       // M2 shout "Fire!" at the fire you found
        case low         // M3 stay low and walk to the door
        case levelClear  // B3 "Level 1 cleared!" with the big badge (after the door opened and the teacher spoke)
        case badges      // B4 the badge shrinks into the first card of the badge list
        case call        // M5 practice call to 911
    }

    @Published private(set) var step: Step = .safety { didSet { showARObjects() } }
    @Published private(set) var checked: Set<Int> = []

    // Home scan
    enum ScanTarget { case door, kitchen }
    enum ScanState { case ready, scanning, saved }
    @Published private(set) var scanTarget: ScanTarget = .door
    @Published private(set) var scanState: ScanState = .ready
    @Published private(set) var scanProgress = 0.0     // 0...1, how full the scan bar is
    private var scanSamples: [SIMD3<Float>] = []        // the spots the middle of the screen pointed at while scanning
    private var scanLostTime = 0.0

    // M1
    @Published private(set) var targetProgress = 0.0   // 0...1, how full the circle is
    @Published private(set) var targetFound = false    // true while the "found!" ring is showing
    @Published private(set) var foundFires: Set<Int> = []   // which of the flames (Tuning.fireHeights) the child has found
    @Published private(set) var lastFoundFire = 0
    private var dwellIndex: Int?                        // the flame the circle is filling for
    @Published private(set) var marbles = 0
    @Published private(set) var rewardTicket = 0       // goes up every time a marble is earned (starts the flying-marble effect)
    @Published private(set) var marbleBump = 0         // goes up when the marble reaches the counter (the counter bounces)

    // M5
    enum CallPhase: Equatable { case ready, question(Int), done }
    static let questions: [(question: String, answer: String)] = [
        ("What’s your emergency?", "“There is a fire in my kitchen.”"),
        ("Where are you?", "“My address is …”"),
        ("Who are you?", "“My name is …”"),
    ]
    private static let questionVoices: [VoiceLine] = [.m5Q1, .m5Q2, .m5Q3]
    @Published private(set) var callPhase: CallPhase = .ready
    @Published private(set) var answersDone = 0        // 0...3 puzzle pieces
    @Published private(set) var callStart: Date?
    @Published private(set) var speechLevel = 0.0      // 0...1, moves the green sound bars
    @Published private(set) var callThresholdDB = Tuning.callMinThresholdDB   // the level a voice must reach (for the debug label)

    // M2
    @Published private(set) var shoutLevel = 0.0       // 0...1, how full the loudness bar is
    @Published private(set) var micMessage: String?    // shown instead of "Listening…" if something is wrong

    // M3
    @Published private(set) var isLow = false          // true while the tablet is held low enough
    @Published private(set) var doorOpened = false     // true once the child is close enough: the door swings open
    @Published private(set) var lowBriefing = true     // "Hold the iPad with one hand" card, shown before the walk starts
    @Published private(set) var voiceMode = false      // true while bent very low: screen dark, the teacher guides by voice
    @Published private(set) var lowLine: VoiceLine = .m3StayLow   // the line shown in the teacher's bubble

    let ar = DemoAR()
    /// Goes up on every restart. Delayed actions (marble landing, next step after a banner) check it and do nothing if it changed.
    private var generation = 0
    let audio = MissionAudio()      // microphone loudness (reused from the PoC)
    private let voice = TeacherVoice()
    private let sfx = HeightSound()
    private var warnIn = 0.0
    private var shoutHeld = 0.0
    private var shoutQuietTime = 0.0
    private var listenTask: Task<Void, Never>?
    private var standingTime = 0.0
    private var sinceLastLine = 99.0
    private var arrivalHeld = 0.0
    private var slipTime = 0.0
    private var almostThereSaid = false
    private var seenSide: DoorSide?          // where the door is right now (left, right, ...)
    private var seenSideTime = 0.0           // how long it has been there
    private var saidSide: DoorSide?          // the last direction the teacher said
    private var sinceDirectionLine = 0.0
    private var callHeld = 0.0
    private var callQuietTime = 0.0
    private var callListenTime = 0.0
    private var callElapsed = 0.0
    private var callRetryIn = 0.0
    private var callBackgroundSum = 0.0
    private var callBackgroundCount = 0
    private var micGranted = false

    static let safetyCheckCount = 4
    var allChecked: Bool { checked.count == Self.safetyCheckCount }

    /// Where the "Goal" mark sits on the loudness bar, 0...1 (worked out from the tuning numbers).
    var shoutGoal: Double {
        (Tuning.shoutThreshold - Tuning.meterFloorDB) / (Tuning.meterTopDB - Tuning.meterFloorDB)
    }

    init() {
        ar.onFrame = { [weak self] dt in self?.tick(dt) }
        // Developer shortcuts (used with the Simulator): `-startAtFindSmoke` skips the safety check,
        // `-startAtShout` jumps straight to the shout screen.
        let arguments = CommandLine.arguments
        // `-testReward` gives one marble after 1 s, to look at the marble effect.
        if arguments.contains("-testReward") {
            Task { try? await Task.sleep(for: .seconds(1)); awardMarble() }
        }
        if Tuning.useHomeScan { beginScan() }
        if arguments.contains("-startAtFindSmoke") || arguments.contains("-startAtShout") || arguments.contains("-startAtLow") || arguments.contains("-startAtLevelClear") || arguments.contains("-startAtCall") {
            checked = Set(0..<Self.safetyCheckCount)
            ar.finishScan()   // the shortcuts skip the home scan: fixed spots
            confirmSafety()
        }
        // `-startAtSafety` opens the safety check (home) with the fixed spots (Simulator preview).
        if arguments.contains("-startAtSafety") { ar.finishScan(); step = .safety }
        // `-startAtScanBuild` shows "Building your home…" and then "Your home is ready!" (Simulator preview).
        if arguments.contains("-startAtScanBuild") { completeScan() }
        if arguments.contains("-startAtShout") {
            step = .shout
            foundFires = Set(Tuning.fireHeights.indices)
            targetFound = true
            beginShout()
        }
        if arguments.contains("-startAtLow") {
            startLow()
        }
        if arguments.contains("-startAtLevelClear") {
            marbles = 3
            showLevelClear()
        }
        if arguments.contains("-startAtCall") {
            startCall()
            // `-callPhase 1...3` shows question 1...3, `-callPhase 4` shows "Call complete".
            let phase = UserDefaults.standard.integer(forKey: "callPhase")
            if phase >= 1 { tapCallButton() }
            if phase >= 2 { answersDone = phase - 1; callPhase = .question(phase - 1); marbles = phase - 1 }
            if phase == 4 { answersDone = 3; callPhase = .done; marbles = 3 }
            // `-callAutoAnswer` passes question 1 after 2 s, as if the child had answered (for screenshots).
            if arguments.contains("-callAutoAnswer") {
                Task { try? await Task.sleep(for: .seconds(2)); answerAccepted(0) }
            }
        }
    }

    func say(_ line: VoiceLine) { voice.say(line) }

    // MARK: Marbles

    // A step was passed: start the flying-marble effect. The number goes up when the marble lands on the counter.
    private func awardMarble() {
        rewardTicket += 1
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.marbleFlightSeconds))
            guard g == generation else { return }
            marbles += 1
            marbleBump += 1
        }
    }

    // MARK: M0

    func toggleCheck(_ index: Int) {
        if checked.contains(index) { checked.remove(index) } else { checked.insert(index) }
    }

    func confirmSafety() {
        guard allChecked else { return }
        targetProgress = 0
        targetFound = false
        foundFires = []
        dwellIndex = nil
        ar.start()   // does nothing if the AR camera is already running (the scan started it)
        step = .findSmoke
        say(.m1FindSmoke)
    }

    // The very first screen: scan the front door and the stove (once, when the app starts).
    private func beginScan() {
        ar.start()
        scanTarget = .door
        scanState = .ready
        scanProgress = 0
        step = .scan
        say(.scanDoor)
    }

    // Which virtual objects the AR camera shows in each step.
    private func showARObjects() {
        switch step {
        case .findSmoke: ar.showObjects(fire: false, smoke: true, outlet: false, door: false)
        case .findOutlet: ar.showObjects(fire: false, smoke: true, outlet: true, door: false)
        case .findFire, .shout: ar.showObjects(fire: true, smoke: true, outlet: true, door: false)
        case .low: ar.showObjects(fire: false, smoke: false, outlet: false, door: true)
        default: ar.showObjects(fire: false, smoke: false, outlet: false, door: false)
        }
    }

    // MARK: A6 · home scan

    var scanLine: VoiceLine {
        switch (scanTarget, scanState) {
        case (.door, .ready):       return .scanDoor
        case (.door, .scanning):    return .scanDoorHold
        case (.door, .saved):       return .scanDoorSaved
        case (.kitchen, .ready):    return .scanKitchen
        case (.kitchen, .scanning): return .scanKitchenHold
        case (.kitchen, .saved):    return .scanDone
        }
    }

    // START SCAN: the child holds the tablet still on the target until the bar is full.
    func startScan() {
        guard scanState == .ready else { return }
        scanSamples = []
        scanLostTime = 0
        scanProgress = 0
        scanState = .scanning
        say(scanLine)
    }

    // STOP SCAN: back to the "ready" picture.
    func stopScan() {
        guard scanState == .scanning else { return }
        scanState = .ready
        scanProgress = 0
        say(scanLine)
    }

    // SCAN AGAIN: throw the saved spot away and scan the same target once more.
    func scanAgain() {
        guard scanState == .saved else { return }
        scanState = .ready
        scanProgress = 0
        say(scanLine)
    }

    // NEXT (after the door): scan the stove.
    func nextScanTarget() {
        guard scanState == .saved, scanTarget == .door else { return }
        scanTarget = .kitchen
        scanState = .ready
        scanProgress = 0
        say(scanLine)
    }

    // DONE (after the stove), or the Home button: the scan is over and the safety check comes next.
    // Anything that was not scanned goes to the fixed spots in Tuning.swift.
    func finishScan() {
        ar.finishScan()
        scanState = .ready
        checked = []
        step = .safety
    }

    // DONE (after the stove): the scan is saved, then "Building your home…" plays for a few seconds
    // and "Your home is ready!" follows. "Let's play" goes on to the safety check.
    func completeScan() {
        ar.finishScan()
        scanState = .ready
        checked = []
        step = .scanBuilding
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.buildSeconds))
            guard g == generation, step == .scanBuilding else { return }
            step = .scanReady
            say(.scanReady)
        }
    }

    func startAfterScan() {
        guard step == .scanReady else { return }
        step = .safety
    }

    private func scanTick(_ dt: Double) {
        guard scanState == .scanning else { return }
        if ar.isSimulated {
            scanProgress += dt / Tuning.scanSeconds     // no camera on the Simulator: just count up
        } else if let point = ar.aimPoint() {
            // "Hold still": if the aimed spot jumps far from where this scan started, start over.
            if let first = scanSamples.first, simd_distance(point, first) > Tuning.scanSteadyMeters {
                scanSamples = []
                scanProgress = 0
            }
            scanSamples.append(point)
            scanLostTime = 0
            scanProgress = min(1, scanProgress + dt / Tuning.scanSeconds)
        } else {
            scanLostTime += dt
            if scanLostTime > Tuning.scanGraceSeconds { scanProgress = max(0, scanProgress - dt / Tuning.scanSeconds) }
        }
        guard scanProgress >= 1 else { return }

        // Full: save the middle of all the samples (the median ignores a few wild ones).
        if let spot = Self.median(scanSamples) {
            if scanTarget == .door { ar.setDoor(at: spot) } else { ar.setFire(at: spot) }
        }
        scanProgress = 1
        scanState = .saved
        say(scanLine)
    }

    private static func median(_ points: [SIMD3<Float>]) -> SIMD3<Float>? {
        guard !points.isEmpty else { return nil }
        func mid(_ values: [Float]) -> Float { values.sorted()[values.count / 2] }
        return SIMD3(mid(points.map(\.x)), mid(points.map(\.y)), mid(points.map(\.z)))
    }

    // DEVELOPER ONLY: jumps to the next step so testing does not need every step. Used by the Skip button
    // (Tuning.showSkipButton). It stops the sounds of the current step first.
    func devSkip() {
        // Wait for a "found" banner or door effect to finish. (On the shout step targetFound stays true, so it is allowed.)
        guard step == .shout || !targetFound, !doorOpened else { return }
        listenTask?.cancel()
        audio.stopListening()
        sfx.stop()
        voiceMode = false
        switch step {
        case .safety:
            checked = Set(0..<Self.safetyCheckCount)
            confirmSafety()
        case .scan:
            finishScan()
        case .scanBuilding:
            step = .scanReady
            say(.scanReady)
        case .scanReady:
            startAfterScan()
        case .findSmoke:
            targetProgress = 0
            step = .findOutlet
            say(.m1FindOutlet)
        case .findOutlet:
            targetProgress = 0
            foundFires = []
            dwellIndex = nil
            step = .findFire
            say(.m1FindFire)
        case .findFire:
            targetProgress = 0
            foundFires = Set(Tuning.fireHeights.indices)
            targetFound = true     // the fire stays "found" while the child shouts, like the real flow
            step = .shout
            beginShout()
        case .shout:
            startLow()
        case .low:
            openDoor()
        case .levelClear:
            step = .badges
        case .badges:
            startCall()
        case .call:
            break
        }
    }

    // There is no Home screen yet, so Back just clears the ticks and stops the voice.
    func goBack() {
        voice.stop()
        checked.removeAll()
    }

    // MARK: Called about 30 times a second while the AR camera is on

    private func tick(_ dt: Double) {
        switch step {
        case .findSmoke: dwell(on: ar.smokeHit, dt)
        case .findOutlet: dwell(on: ar.outletHit, dt)
        case .findFire:  fireDwell(dt)
        case .scan:      scanTick(dt)
        case .shout:     shoutTick(dt)
        case .low:       lowTick(dt)
        case .call:      callTick(dt)
        default: break
        }
    }

    // MARK: M1 · find the smoke, then the fire

    // The circle fills while the target stays inside it, and empties a bit faster when it leaves,
    // so a quick glance does not count.
    private func dwell(on target: ScreenHit?, _ dt: Double) {
        guard !targetFound else { return }
        let inside = target.map { hit in
            hypot(hit.point.x - ar.viewCenter.x, hit.point.y - ar.viewCenter.y) <= Tuning.ringRadius
        } ?? false
        let change = inside ? dt / Tuning.dwellSeconds : -dt / Tuning.dwellSeconds * Tuning.dwellDrainSpeed
        targetProgress = min(max(targetProgress + change, 0), 1)
        if targetProgress >= 1 { targetWasFound() }
    }

    // Smoke (or the plug) found: show the "found!" ring for a moment, then the next search starts:
    // smoke -> plug -> stove fire.
    private func targetWasFound() {
        let wasSmoke = step == .findSmoke
        targetFound = true
        say(wasSmoke ? .m1SmokeFound : .m1OutletFound)
        // No marble here: the marble for step 1 comes when the stove fire is found (one marble per step, as in Figma).
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.foundBannerSeconds))
            guard g == generation else { return }
            targetProgress = 0
            targetFound = false
            foundFires = []
            dwellIndex = nil
            step = wasSmoke ? .findOutlet : .findFire
            say(wasSmoke ? .m1FindOutlet : .m1FindFire)
        }
    }

    // Fire search: there are several flames. The circle fills for the flame closest to the middle that has not been found yet.
    private func fireDwell(_ dt: Double) {
        guard !targetFound else { return }
        var best: (index: Int, distance: CGFloat)?
        for (index, hit) in ar.fireHits.enumerated() where !foundFires.contains(index) {
            guard let hit else { continue }
            let distance = hypot(hit.point.x - ar.viewCenter.x, hit.point.y - ar.viewCenter.y)
            if distance <= Tuning.ringRadius && distance < (best?.distance ?? .infinity) { best = (index, distance) }
        }
        if let best, best.index != dwellIndex {   // a different flame: start the circle again
            dwellIndex = best.index
            targetProgress = 0
        }
        let change = best != nil ? dt / Tuning.dwellSeconds : -dt / Tuning.dwellSeconds * Tuning.dwellDrainSpeed
        targetProgress = min(max(targetProgress + change, 0), 1)
        if targetProgress >= 1, let index = dwellIndex { fireWasFound(index) }
    }

    // One flame found. Not the last one: keep looking. The last one: marble, then the shout step.
    private func fireWasFound(_ index: Int) {
        foundFires.insert(index)
        lastFoundFire = index
        targetFound = true
        let allFound = foundFires.count >= Tuning.fireHeights.count
        if allFound { say(.m1FireFound) }
        if allFound { awardMarble() }
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.foundBannerSeconds))
            guard g == generation else { return }
            if allFound {
                // The flames stay "found" (marked) while the child shouts at them.
                step = .shout
                beginShout()
            } else {
                targetProgress = 0
                targetFound = false
                dwellIndex = nil
            }
        }
    }

    // MARK: M2 · shout at the fire

    private func beginShout() {
        shoutHeld = 0
        shoutQuietTime = 0
        shoutLevel = 0
        micMessage = nil
        say(.m2Shout)
        listenTask?.cancel()
        listenTask = Task {
            guard await audio.requestMicrophone() else {
                micMessage = "Turn on Microphone in Settings."
                return
            }
            // Wait until the teacher has finished, so the microphone does not hear the teacher.
            try? await Task.sleep(for: .seconds(Tuning.shoutListenDelay))
            guard !Task.isCancelled, step == .shout else { return }
            do { try audio.listen() } catch { micMessage = "The microphone is not working." }
        }
    }

    private func shoutTick(_ dt: Double) {
        guard audio.isListening else { return }
        let decibels = audio.level
        shoutLevel = min(max((decibels - Tuning.meterFloorDB) / (Tuning.meterTopDB - Tuning.meterFloorDB), 0), 1)
        guard !voice.isBusy else { shoutHeld = 0; return }   // ignore the teacher's own voice

        // Loud enough for a short moment passes. The judge is volume, not words.
        if decibels >= Tuning.shoutThreshold { shoutHeld += dt } else { shoutHeld = max(0, shoutHeld - dt) }
        shoutQuietTime = shoutHeld > 0 ? 0 : shoutQuietTime + dt

        if shoutHeld >= Tuning.shoutDuration {
            audio.stopListening()
            awardMarble()
            startLow()
        } else if shoutQuietTime >= Tuning.shoutReminderSeconds {
            shoutQuietTime = 0
            say(.m2Louder)
        }
    }

    // MARK: M3 · stay low and go to the door

    private func startLow() {
        isLow = false
        doorOpened = false
        standingTime = 0
        sinceLastLine = 0
        arrivalHeld = 0
        slipTime = 0
        almostThereSaid = false
        seenSide = nil
        seenSideTime = 0
        saidSide = nil
        sinceDirectionLine = 0
        voiceMode = false
        lowBriefing = true
        warnIn = 1.5
        ar.setDoorOpen(false)
        step = .low
        sayLow(.m3TwoWays)   // first the "2 ways to stay low" card; the walk starts when the child taps Got it
    }

    // The child tapped "Got it": the walk begins.
    func startWalking() {
        guard lowBriefing else { return }
        lowBriefing = false
        // "Standing height" = how the child holds the tablet right now. Without this, the height reached earlier
        // (for example while looking up at the ceiling smoke) would count as standing, and a normal hold would look "low".
        ar.resetStandingHeight()
        sinceLastLine = 0
        sayLow(.m3StayLow)
    }

    // Says a line and shows it in the bubble. Resets the "time since the last line" counter.
    private func sayLow(_ line: VoiceLine) {
        lowLine = line
        sinceLastLine = 0
        voice.say(line)
    }

    private func lowTick(_ dt: Double) {
        guard !lowBriefing, !doorOpened else { return }   // waiting for "Got it", or the door effect is playing
        sinceLastLine += dt
        // A little hysteresis (0.05 m) so the picture does not flicker right at the edge.
        let drop = ar.heightDrop
        let nowLow = isLow ? drop >= Tuning.lowDrop - 0.05 : drop >= Tuning.lowDrop

        if nowLow != isLow {
            isLow = nowLow
            standingTime = 0
            if nowLow {
                sfx.good()                   // happy "ding-ding"
                if sinceLastLine >= 3 { sayLow(.m3GreatJob) }   // "Great job! Stay low and keep going."
            }
            warnIn = 0.5
        } else if !nowLow {
            standingTime += dt
            // Standing up again: remind them, but not too often.
            if standingTime >= 1.5 && sinceLastLine >= Tuning.uprightReminderSeconds {
                sayLow(.m3StayLow)
            }
        }

        warningTick(drop: drop, nowLow: nowLow, dt)
        voiceTick(drop: drop, dt)
        directionTick(dt)

        // Close enough to the door (and low, if required) for a moment: the door opens by itself.
        let atDoor = ar.doorDistance <= Tuning.doorOpenRange && (isLow || !Tuning.requireLowAtDoor)
        arrivalHeld = atDoor ? arrivalHeld + dt : 0
        if arrivalHeld >= Tuning.doorOpenHold { openDoor() }
    }

    // While the tablet is too high, a warning beep repeats: the higher it is, the higher and faster the beeps.
    // It keeps playing while the teacher talks, just quieter, so it sits in the background.
    private func warningTick(drop: Double, nowLow: Bool, _ dt: Double) {
        guard !nowLow else { return }
        warnIn -= dt
        guard warnIn <= 0 else { return }
        let danger = 1 - min(max(drop / Tuning.lowDrop, 0), 1)   // 1 = standing, 0 = almost low
        warnIn = Tuning.warnSlowSeconds + (Tuning.warnFastSeconds - Tuning.warnSlowSeconds) * danger
        sfx.warning(danger: danger, quieter: voice.isBusy)
    }

    // Voice mode: when the child is bent very low, the screen goes dark and the teacher guides by voice
    // ("That's low enough!", "Lower!"). Not low enough: the child watches the screen as usual.
    // The way to the door ("The door is on your left") is told in both modes, by `directionTick`.
    private func voiceTick(drop: Double, _ dt: Double) {
        if !voiceMode {
            guard drop >= Tuning.voiceModeDrop else { return }
            voiceMode = true
            slipTime = 0
            sfx.great()                 // rising chime
            sayLow(.m3LowEnough)        // "That's low enough! Keep going. I'll guide you."
            return
        }
        if drop < Tuning.voiceModeExitDrop {
            voiceMode = false           // came back up: the screen is back
            return
        }

        // Wait until the teacher has finished talking and a short gap has passed.
        let canSpeak = sinceLastLine >= Tuning.voiceCoachGap && !voice.isBusy

        slipTime = drop < Tuning.voiceModeDrop ? slipTime + dt : 0

        guard canSpeak else { return }
        if slipTime >= Tuning.voiceSlipSeconds {
            slipTime = 0
            sayLow(.m3Lower)
        }
    }

    // Where the front door is, seen from where the child stands and the way the tablet points.
    enum DoorSide {
        case ahead, left, right, behind
        var line: VoiceLine {
            switch self {
            case .ahead: .m3DoorAhead
            case .left: .m3DoorLeft
            case .right: .m3DoorRight
            case .behind: .m3DoorBehind
            }
        }
    }

    // Which way the door is now. Near a border the old side is kept until the angle is 10 degrees past it,
    // so the teacher does not flip between "straight ahead" and "on your left".
    private func doorSide() -> DoorSide {
        let degrees = abs(ar.doorAngle * 180 / .pi)
        let margin = (seenSide == .ahead ? 10.0 : -10.0, seenSide == .behind ? -10.0 : 10.0)
        if degrees <= Tuning.doorAheadDegrees + margin.0 { return .ahead }
        if degrees >= Tuning.doorBehindDegrees + margin.1 { return .behind }
        return ar.doorAngle < 0 ? .left : .right
    }

    // The teacher tells the way to the front door: when the walk starts, when the way changes (the child turned),
    // and again every `doorDirectionRepeat` seconds. Height lines ("Lower!", "Stay low") go first: they run before this.
    private func directionTick(_ dt: Double) {
        guard Tuning.doorDirectionCoach else { return }
        sinceDirectionLine += dt
        let side = doorSide()
        // The way must stay the same for a moment, so a quick sweep of the tablet does not make the teacher talk.
        if side == seenSide { seenSideTime += dt } else { seenSide = side; seenSideTime = 0 }
        // Standing up: "Stay low" comes first, so direction lines wait.
        if !isLow && standingTime >= 1.5 { return }

        guard sinceLastLine >= Tuning.voiceCoachGap, !voice.isBusy else { return }
        if Tuning.voiceAlmostThere && !almostThereSaid && ar.doorDistance <= Tuning.almostThereRange {
            almostThereSaid = true
            sayLow(.m3AlmostThere)
            return
        }
        // Close to the door, "straight ahead" is not repeated; a turn the wrong way is still told.
        guard seenSideTime >= Tuning.doorDirectionHold, !(almostThereSaid && side == .ahead) else { return }
        if side != saidSide || sinceDirectionLine >= Tuning.doorDirectionRepeat {
            saidSide = side
            sinceDirectionLine = 0
            sayLow(side.line)
        }
    }

    // MARK: M4 · the door opens

    // The child touched the door (or walked up to it): it opens right away.
    func touchDoor() {
        guard step == .low, !lowBriefing, !doorOpened else { return }
        openDoor()
    }

    // The door swings open, the teacher says "You made it out!", then the "Level 1 cleared!" screen appears.
    private func openDoor() {
        doorOpened = true
        ar.setDoorOpen(true)
        voiceMode = false   // the screen comes back for the success moment
        sfx.stop()
        awardMarble()
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.doorToSuccessDelay))
            guard g == generation else { return }
            say(.m4Outside)
            // Wait until the teacher has finished (with a cap), so the voice is never cut off by the next screen.
            try? await Task.sleep(for: .seconds(0.6))
            var waited = 0.6
            while voice.isBusy && waited < Tuning.outsideVoiceMaxSeconds {
                try? await Task.sleep(for: .seconds(0.1))
                waited += 0.1
            }
            guard g == generation else { return }
            try? await Task.sleep(for: .seconds(Tuning.afterVoicePause))
            guard g == generation else { return }
            showLevelClear()
        }
    }

    // MARK: B3 / B4 · level cleared, then the badge list

    // "Level 1 cleared!" shows for a few seconds, then the badge shrinks into the badge list.
    private func showLevelClear() {
        step = .levelClear
        sfx.great()   // rising chime
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.levelClearSeconds))
            guard g == generation, step == .levelClear else { return }
            withAnimation(.easeInOut(duration: Tuning.badgeShrinkSeconds)) { step = .badges }
        }
    }

    // MARK: M5 · practice call to 911

    func startCall() {
        callPhase = .ready
        answersDone = 0
        callStart = nil
        step = .call
        say(.m5BeforeCall)
    }

    // The child taps the green button on the practice phone: the call starts and the operator asks question 1.
    func tapCallButton() {
        guard callPhase == .ready else { return }
        callStart = Date()
        askQuestion(0)
    }

    private func askQuestion(_ index: Int) {
        callPhase = .question(index)
        callHeld = 0
        callQuietTime = 0
        callElapsed = 0
        callListenTime = 0
        callBackgroundSum = 0
        callBackgroundCount = 0
        callRetryIn = 0
        micMessage = nil
        say(Self.questionVoices[index])
        listenTask?.cancel()
        listenTask = Task {
            micGranted = await audio.requestMicrophone()
            if !micGranted { micMessage = "Turn on Microphone in Settings." }
        }
    }

    // Demo rule: if the microphone hears a voice, the answer counts. No words are checked.
    // The "voice level" is not fixed: the app first measures how noisy the room is for a moment,
    // and a voice is anything a bit louder than that (Tuning.callVoiceMarginDB), but never quieter than
    // Tuning.callMinThresholdDB. So it works in a quiet home and in a noisy classroom.
    private func callTick(_ dt: Double) {
        guard case .question(let index) = callPhase else { speechLevel = 0; return }
        callElapsed += dt

        // Start (or restart) the microphone a little after the operator starts talking, so it does not hear the operator.
        if !audio.isListening {
            speechLevel = 0
            guard micGranted, callElapsed >= Tuning.callListenDelay, !voice.isBusy || callElapsed > 5 else { return }
            callRetryIn -= dt
            if callRetryIn <= 0 {
                callRetryIn = 1   // if it fails, try again every second
                do {
                    try audio.listen()
                    callListenTime = 0
                    micMessage = nil
                } catch {
                    micMessage = "Starting the microphone…"
                }
            }
            return
        }

        let decibels = audio.level
        speechLevel = min(max((decibels - Tuning.meterFloorDB) / (-25 - Tuning.meterFloorDB), 0), 1)
        callListenTime += dt
        if voice.isBusy && callListenTime < 3 { callHeld = 0; return }   // ignore the operator's own voice

        // First moments: learn the background noise of the room.
        if callListenTime < Tuning.callCalibrateSeconds {
            callBackgroundSum += decibels
            callBackgroundCount += 1
            callThresholdDB = Tuning.callMinThresholdDB
            return
        }
        let background = callBackgroundCount > 0 ? callBackgroundSum / Double(callBackgroundCount) : -100
        callThresholdDB = max(background + Tuning.callVoiceMarginDB, Tuning.callMinThresholdDB)

        // A voice for a short moment passes.
        if decibels >= callThresholdDB { callHeld += dt } else { callHeld = max(0, callHeld - dt) }
        callQuietTime = callHeld > 0 ? 0 : callQuietTime + dt

        if callHeld >= Tuning.callVoiceHold {
            answerAccepted(index)
        } else if callQuietTime >= Tuning.quietReminderTime {
            callQuietTime = 0
            say(Self.questionVoices[index])   // ask again
        }
    }

    private func answerAccepted(_ index: Int) {
        audio.stopListening()
        speechLevel = 0
        answersDone = index + 1
        awardMarble()
        let g = generation
        Task {
            try? await Task.sleep(for: .seconds(Tuning.callNextDelay))
            guard g == generation else { return }
            if index + 1 < Self.questions.count {
                askQuestion(index + 1)
            } else {
                callPhase = .done
                say(.m5Done)
            }
        }
    }

    // Back to the start of the GAME (the safety check). The home scan is NOT redone: the AR camera keeps running,
    // so the saved door / fire / smoke spots stay valid. Used by the "Back to start" button after the call
    // and by the hidden button (long-press the marble counter).
    func restart() {
        generation += 1          // cancels delayed actions that are still waiting
        listenTask?.cancel()
        audio.stop()
        voice.stop()
        sfx.stop()
        ar.setDoorOpen(false)
        checked = []
        marbles = 0
        targetProgress = 0
        targetFound = false
        foundFires = []
        dwellIndex = nil
        doorOpened = false
        isLow = false
        voiceMode = false
        lowBriefing = true
        callPhase = .ready
        answersDone = 0
        callStart = nil
        step = .safety
    }
}
