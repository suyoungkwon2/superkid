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
    static let fireSpriteHeightAt1m = 360.0
    static let fireSpriteMinHeight = 90.0
    static let fireSpriteMaxHeight = 320.0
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
    /// How long "Fire found!" / "Smoke found!" stays on screen before the next step.
    static let foundBannerSeconds = 1.6
}
