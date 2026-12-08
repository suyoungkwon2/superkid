import Foundation

enum Tuning {
    static let scanConfirmationDuration = 0.5
    static let updateInterval = 0.1
    static let shoutThreshold = -36.0
    static let shoutDuration = 0.2
    static let shoutGapTolerance = 0.15
    static let speechThreshold = -38.0
    static let speechDuration = 0.4
    static let audioSettlingTime = 0.35
    static let quietReminderTime = 7.0
    static let lowHeightRatio = 0.72
    static let uprightGraceTime = 3.0
    static let arrivalRadius = 0.55
    static let minimumRouteDistance = 1.15
    static let minimumTableElevation = 0.30
    static let lowArrivalDuration = 0.8
    static let spreadInterval = 1.25

    // MARK: - New demo (Figma flow). Adjust these on site.

    /// Seconds the fire (or smoke) must stay inside the circle. The circle fills while it does.
    static let dwellSeconds = 1.0
    /// When the target leaves the circle, the circle empties this many times faster than it filled.
    static let dwellDrainSpeed = 1.5
    /// Radius of the target circle in screen points (the Figma ring is 350 wide).
    static let ringRadius = 175.0
    /// Where the virtual fire is placed, measured from where the child stands when M1 starts.
    /// Stand so that the real stove is roughly in this direction, then the fire sits on it.
    static let fireDistance = 2.0          // meters ahead
    static let fireBearingDegrees = 60.0   // 0 = straight ahead, positive = to the right, negative = to the left
    static let fireBelowCamera = 0.15      // meters below the tablet, measured to the middle of the flame
    /// On screen the flame is this many points tall when it is 1 meter away (it shrinks with distance).
    static let fireSpriteHeightAt1m = 200.0
    static let fireSpriteMinHeight = 50.0
    static let fireSpriteMaxHeight = 180.0
    /// The child must find this many flames, so there is one height per flame (meters). The first flame is on the stove
    /// the child scanned; the others are spread around the kitchen. Different sizes on purpose: small ones are harder to spot.
    static let fireHeights: [Float] = [0.26]
    /// Where the other flames go, as turns from the stove direction seen from where the child scanned:
    /// `yaw` degrees to the right (negative = left), `pitch` degrees up (negative = down, so it lands on counters or the floor).
    /// A ray is shot that way and the flame sits on the first real surface it hits. Needs one entry per flame after the first.
    static let fireSpread: [(yaw: Double, pitch: Double)] = [(-42, -14), (38, -32)]
    /// The sparking plug (Figma "Group 148"): the picture is this tall in meters. It sits on the first wall or counter that a ray
    /// hits, `yaw` degrees to the side of the stove (negative = left) and `pitch` degrees up (negative = down). Change the yaw if
    /// the plug ends up somewhere silly in your room.
    static let outletHeight: Float = 0.5
    static let outletSpread: (yaw: Double, pitch: Double) = (-45, -12)   // pitch is no longer used: the plug is placed by level rays on a wall
    /// The middle of the plug is this many meters above the stove flame (about the height of real wall sockets above a counter).
    static let outletAboveStove: Float = 0.15
    /// If no wall was found for the plug yet, look again this often (seconds) while the plug is off screen.
    static let outletRetrySeconds = 0.5
    /// The flat plug picture on the Simulator (points tall at 1 m, with a smallest and largest size).
    static let outletSpriteHeightAt1m = 300.0
    static let outletSpriteMinHeight = 140.0
    static let outletSpriteMaxHeight = 320.0
    /// The smoke cloud floats above the fire, this many meters above the tablet's starting height.
    /// (Tablet at chest height ~1.1 m, ceiling ~2.4 m, so about 1.2 m. Raise it if the ceiling is higher.)
    static let smokeAboveCamera = 1.2
    /// The smoke picture is this many points wide when it is 1 meter away.
    static let smokeSpriteWidthAt1m = 900.0
    static let smokeSpriteMinWidth = 240.0
    static let smokeSpriteMaxWidth = 560.0
    // M2 shout. The loudness bar runs from `meterFloorDB` (empty) to `meterTopDB` (full).
    // Shouting past `shoutThreshold` (the "Goal" mark on the bar) for `shoutDuration` seconds passes.
    // Both values are in dB; closer to 0 is louder. Try it on the iPad and adjust.
    static let meterFloorDB = -60.0
    static let meterTopDB = -30.7
    /// The microphone starts listening this long after the teacher starts talking, so it does not hear the teacher.
    static let shoutListenDelay = 1.8
    /// If the child stays quiet this long, the teacher says "Louder!".
    static let shoutReminderSeconds = 8.0
    // M3 stay low & go. "Drop" = how many meters lower the tablet is than when the child stood up straight.
    /// The child counts as "low" once the tablet has dropped this much (about a crouch).
    static let lowDrop = 0.30
    /// On the height gauge, the child's picture reaches the bottom of the tube at this drop.
    static let gaugeFullDrop = 0.42
    /// Smoke is fully down (covers over half the screen) while the drop is below this; fully up at `lowDrop`.
    static let smokeStandingDrop = 0.05
    /// Where the smoke's lower edge sits, as a fraction of the screen height (0 = top, 1 = bottom).
    static let smokeBottomStanding = 0.64   // standing: over half the screen
    static let smokeBottomLow = 0.10        // crouching: pulled up almost out of view
    /// The door is this far from the starting spot, turned by this angle (negative = left, positive = right).
    /// Placeholder until the real door spot is set on site.
    static let doorDistance = 3.0
    static let doorBearingDegrees = -30.0
    /// Height of the tablet above the floor when standing (used to put the door guide at floor level).
    static let cameraHeightAboveFloor = 1.1
    /// The teacher repeats "Stay low" at most this often while the child stands up.
    static let uprightReminderSeconds = 6.0
    // M3 voice mode. When the child is bent very low (crawling, tablet in one hand), the screen goes dark and
    // the teacher guides by voice only. "Drop" is in meters, like `lowDrop`.
    /// Voice mode starts when the tablet has dropped this much (deeper than `lowDrop`).
    static let voiceModeDrop = 0.42
    /// Voice mode ends (screen comes back) when the drop gets smaller than this. Lower than `voiceModeDrop` so it does not flicker.
    static let voiceModeExitDrop = 0.36
    /// In voice mode, if the child rises above `voiceModeDrop` for this long (seconds), the teacher says "Lower!".
    static let voiceSlipSeconds = 1.5
    /// Least time (seconds) between two coaching lines, so the teacher does not talk over herself.
    static let voiceCoachGap = 4.0
    // M3 door directions. The teacher tells the child where the front door is, from where they stand right now
    // ("The door is on your left", "...behind you", "...straight ahead"). Works with and without voice mode.
    /// false = no direction lines (only the green arrow on screen).
    static let doorDirectionCoach = true
    /// The door counts as "straight ahead" within this many degrees of where the tablet points, and as "behind you"
    /// beyond `doorBehindDegrees`. In between it is "on your left / right".
    static let doorAheadDegrees = 30.0
    static let doorBehindDegrees = 120.0
    /// The direction must stay the same this long (seconds) before the teacher says it, so a quick turn does not count.
    static let doorDirectionHold = 1.0
    /// If the direction has not changed, the teacher says it again after this many seconds.
    static let doorDirectionRepeat = 10.0
    /// "Almost there! Stay low." is said once when the door is this close (meters). false = never.
    static let voiceAlmostThere = true
    static let almostThereRange = 2.0
    // M3 sound effects (made in code, no files). While the tablet is too high a warning beep repeats;
    // the higher the child stands, the higher the pitch and the faster the beeps. Getting low plays a happy chime.
    static let soundEffects = true
    /// 0...1, how loud the effects are compared to the teacher's voice.
    static let sfxVolume: Float = 0.7
    /// Warning beeps keep playing while the teacher talks, but this much quieter (1 = same volume) so the words stay clear.
    static let sfxVolumeWhileTalking: Float = 0.45
    /// Beep pitch (Hz) just above "low enough" and when standing straight.
    static let warnLowHz = 520.0
    static let warnHighHz = 980.0
    /// Seconds between beeps just above "low enough" (slow) and when standing straight (fast).
    static let warnSlowSeconds = 1.8
    static let warnFastSeconds = 0.6
    // M4 door. The door picture is drawn 2 m tall; on screen that is this many points tall at 1 m away.
    static let doorSpriteHeightAt1m = 1790.0
    /// The door opens by itself once the child is this close to it (meters, measured on the floor).
    static let doorOpenRange = 1.2
    /// Must the tablet be held low for the door to open? (true = yes, the lesson is "stay low until you are out")
    static let requireLowAtDoor = true
    /// The child must stay in range this long (seconds) so walking past quickly does not open it.
    static let doorOpenHold = 0.4
    /// How long the door takes to swing open. The success screen appears shortly after.
    static let doorOpenSeconds = 1.0
    static let doorToSuccessDelay = 1.5
    /// After the door opens, the teacher says "You made it out!". We wait for the voice to end, at most this long (seconds).
    static let outsideVoiceMaxSeconds = 6.0
    /// A short quiet moment after the voice, before the "Level 1 cleared!" screen.
    static let afterVoicePause = 0.5
    /// "Level 1 cleared!" stays this long before the badge shrinks into the badge list.
    static let levelClearSeconds = 4.5
    /// How long the badge takes to shrink into the first card of the badge list.
    static let badgeShrinkSeconds = 0.9
    /// How far (points) the background clouds start away from the middle; they glide in over `cloudGatherSeconds`.
    static let cloudGatherDistance = 70.0
    static let cloudGatherSeconds = 4.5
    // M5 call. The operator asks, then the microphone starts listening this long after (so it does not hear the operator).
    static let callListenDelay = 2.2
    /// Demo rule for the call: any voice passes. The app measures the room's background noise for this many seconds first,
    /// then a voice is `callVoiceMarginDB` louder than that, but never quieter than `callMinThresholdDB` (dB, 0 = loudest).
    static let callCalibrateSeconds = 0.6
    static let callVoiceMarginDB = 8.0
    static let callMinThresholdDB = -52.0
    /// How long (seconds) the voice must be heard to count.
    static let callVoiceHold = 0.25
    /// Pause after a correct answer before the next question.
    static let callNextDelay = 1.6
    // Marble reward effect (a marble pops up, flies to the counter, the counter bounces).
    /// Seconds from the pop until the marble reaches the counter (and the number goes up).
    static let marbleFlightSeconds = 1.15
    /// How long the pink "+1 marble" tag stays under the counter.
    static let marbleTagSeconds = 1.4
    /// Shows a small line on the shout and call screens with the current microphone level and the goal (in dB).
    /// Handy for tuning on site. Set to false before the real presentation.
    static let showMicDebug = true
    /// Hidden "back to start" button: press and hold the marble counter this long (seconds). Make it tiny (0.05) for a plain tap.
    static let resetHoldSeconds = 0.8
    /// Developer button on the left edge that jumps to the next step. Set to false before the demo.
    static let showSkipButton = true
    // Home scan (before the game). The child points the tablet at the front door, then at the stove, and holds still.
    // The door, fire and smoke are then placed on those real spots. false = skip the scan and use the fixed spots above.
    static let useHomeScan = true
    /// Hold the tablet steady on the target this long (seconds) to save it.
    static let scanSeconds = 2.5
    /// "Building your home…" is only for show: the screen stays this long (seconds) before "Your home is ready!".
    static let buildSeconds = 5.0
    /// If the tablet loses the target for longer than this (seconds), the progress bar starts to empty.
    static let scanGraceSeconds = 0.4
    /// If the aimed spot moves more than this (meters) during a scan, the scan starts over ("hold still").
    static let scanSteadyMeters: Float = 0.5
    /// The flame floats this far above the spot the child pointed at (meters), and is pulled this far toward the child.
    static let fireAboveSurface: Float = 0.15
    static let fireTowardChild: Float = 0.10
    /// The smoke hangs this far below the real ceiling (meters). If no ceiling is found, `smokeAboveCamera` is used.
    static let smokeBelowCeiling: Float = 0.35
    /// The door picture is pulled this far off the wall toward the child (meters), so it stands clearly in front of the
    /// real door instead of sinking into the wall. It always faces the child.
    static let doorSetBack: Float = 0.35
    /// How long "Fire found!" / "Smoke found!" stays on screen before the next step.
    static let foundBannerSeconds = 1.6
}
