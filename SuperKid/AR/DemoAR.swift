import ARKit
import RealityKit
import SwiftUI

// Where a virtual object appears on screen (in the AR view's own coordinates).
struct ScreenHit: Equatable {
    var point: CGPoint
    var distance: Float   // meters from the tablet
}

// The camera + AR tracking for the new demo flow (replaces the PoC's RoomAR).
// It does three jobs:
//   1. runs ARKit (LiDAR scene mesh is switched on when the iPad has it),
//   2. places the virtual fire once, relative to where the child starts,
//   3. tells the rest of the app where the fire is on screen, about 30 times a second.
@MainActor
final class DemoAR: NSObject, ObservableObject {
    let view = ARView(frame: .zero, cameraMode: .ar, automaticallyConfigureSession: false)

    @Published private(set) var isTracking = false
    @Published private(set) var fireHit: ScreenHit?
    @Published private(set) var smokeHit: ScreenHit?
    /// How far the tablet is below the child's standing height, in meters (smoothed). 0 = standing straight.
    @Published private(set) var heightDrop = 0.0
    /// Where the front door is on screen (nil if behind or off screen), how far away it is on the floor
    /// (meters), and which way to turn (radians, negative = left, positive = right).
    @Published private(set) var doorHit: ScreenHit?
    @Published private(set) var doorDistance = Double.infinity
    @Published private(set) var doorAngle = 0.0

    /// Called on every update with the seconds since the last one.
    var onFrame: ((Double) -> Void)?

    /// The middle of the screen, where the target circle is drawn.
    var viewCenter: CGPoint { CGPoint(x: view.bounds.midX, y: view.bounds.midY) }

    /// True on the Simulator, where there is no AR camera. The fire then sits at a fixed spot
    /// that can be dragged with a finger, so the screens can still be tried without an iPad.
    let isSimulated = !ARWorldTrackingConfiguration.isSupported
    @Published var simulatedFirePoint = CGPoint(x: 1064, y: 666)
    @Published var simulatedSmokePoint = CGPoint(x: 300, y: 260)
    @Published var simulatedDrop = 0.0          // Simulator: slider for how low the child is
    @Published var simulatedDoorDistance = 3.0  // Simulator: slider for how far the door is

    private var timer: Timer?
    private var lastTimestamp: TimeInterval?
    private var fireWorld: SIMD3<Float>?
    private var smokeWorld: SIMD3<Float>?
    private var doorWorld: SIMD3<Float>?
    private var standingY: Float?

    override init() {
        super.init()
        view.renderOptions.insert(.disableMotionBlur)
        // Simulator only: `-simDrop 0.4` starts with the child already crouched 0.4 m.
        simulatedDrop = UserDefaults.standard.double(forKey: "simDrop")
        // `-simDoor 1.0` starts with the door 1.0 m away.
        if UserDefaults.standard.object(forKey: "simDoor") != nil { simulatedDoorDistance = UserDefaults.standard.double(forKey: "simDoor") }
    }

    func start() {
        guard timer == nil else { return }
        fireWorld = nil
        smokeWorld = nil
        doorWorld = nil
        standingY = nil
        heightDrop = 0
        if !isSimulated {
            let configuration = ARWorldTrackingConfiguration()
            configuration.planeDetection = [.horizontal]
            if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
                configuration.sceneReconstruction = .mesh   // LiDAR iPads only
            }
            view.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        }
        let timer = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    /// Forget how high the tablet was before. The next frame sets the new "standing" height.
    /// Needed because earlier steps (looking up at the ceiling smoke) raise the tablet higher than normal.
    func resetStandingHeight() {
        standingY = nil
        heightDrop = 0
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        lastTimestamp = nil
        if !isSimulated { view.session.pause() }
        isTracking = false
        fireHit = nil
        smokeHit = nil
    }

    private func update() {
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(now - (lastTimestamp ?? now), 0.2)
        lastTimestamp = now

        if isSimulated {
            // Developer shortcut: `-simFireInRing` keeps the fire in the middle, to watch the circle fill.
            if CommandLine.arguments.contains("-simFireInRing") {
                simulatedFirePoint = viewCenter
                simulatedSmokePoint = viewCenter
            }
            isTracking = true
            fireHit = ScreenHit(point: simulatedFirePoint, distance: 2)
            smokeHit = ScreenHit(point: simulatedSmokePoint, distance: 2)
            heightDrop = smoothed(heightDrop, toward: simulatedDrop, dt)
            doorHit = ScreenHit(point: CGPoint(x: 260, y: 470), distance: Float(simulatedDoorDistance))
            doorDistance = simulatedDoorDistance
            doorAngle = -0.5
            onFrame?(dt)
            return
        }

        guard let frame = view.session.currentFrame, case .normal = frame.camera.trackingState else {
            if isTracking { isTracking = false }
            fireHit = nil
            smokeHit = nil
            doorHit = nil
            // Keep the game ticking even when the camera is not tracking (for example on the 911 call
            // screen, where the camera is not shown). The microphone steps need these ticks.
            onFrame?(dt)
            return
        }
        if !isTracking { isTracking = true }

        let camera = frame.camera.transform
        let cameraPosition = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
        if fireWorld == nil {
            let fire = firePosition(startingAt: camera)
            fireWorld = fire
            // The smoke floats straight above the fire, up near the ceiling.
            smokeWorld = SIMD3(fire.x, cameraPosition.y + Float(Tuning.smokeAboveCamera), fire.z)
            doorWorld = doorPosition(startingAt: camera)
        }

        // Standing height = the highest the tablet has been. Crouching lowers the tablet below it.
        standingY = max(standingY ?? cameraPosition.y, cameraPosition.y)
        let drop = Double((standingY ?? cameraPosition.y) - cameraPosition.y)
        heightDrop = smoothed(heightDrop, toward: drop, dt)

        if let doorWorld {
            let flat = SIMD2(doorWorld.x - cameraPosition.x, doorWorld.z - cameraPosition.z)
            doorDistance = Double(simd_length(flat))
            doorAngle = angle(toward: flat, camera: camera)
            // The guide arrow floats about a meter above the floor, where the door is.
            doorHit = screenHit(of: doorWorld, cameraPosition: cameraPosition, camera: camera)
        }

        fireHit = screenHit(of: fireWorld, cameraPosition: cameraPosition, camera: camera)
        smokeHit = screenHit(of: smokeWorld, cameraPosition: cameraPosition, camera: camera)
        onFrame?(dt)
    }

    // The fire goes `fireDistance` meters from the starting spot, turned by `fireBearingDegrees`
    // to the right of where the tablet faces. All three numbers are in Tuning.swift.
    private func firePosition(startingAt camera: simd_float4x4) -> SIMD3<Float> {
        let position = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
        var forward = SIMD2<Float>(-camera.columns.2.x, -camera.columns.2.z)   // tablet's facing, flat on the floor
        if simd_length(forward) < 0.01 { forward = [0, -1] }                    // looking straight down/up: use a default
        forward = simd_normalize(forward)
        let right = SIMD2<Float>(-forward.y, forward.x)
        let bearing = Float(Tuning.fireBearingDegrees * .pi / 180)
        let direction = forward * cos(bearing) + right * sin(bearing)
        let distance = Float(Tuning.fireDistance)
        return SIMD3(position.x + direction.x * distance,
                     position.y - Float(Tuning.fireBelowCamera),
                     position.z + direction.y * distance)
    }

    // The door is `doorDistance` meters from the starting spot, turned by `doorBearingDegrees`.
    // Its height is a meter above the floor, which is `cameraHeightAboveFloor` below the starting tablet height.
    private func doorPosition(startingAt camera: simd_float4x4) -> SIMD3<Float> {
        let position = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
        var forward = SIMD2<Float>(-camera.columns.2.x, -camera.columns.2.z)
        if simd_length(forward) < 0.01 { forward = [0, -1] }
        forward = simd_normalize(forward)
        let right = SIMD2<Float>(-forward.y, forward.x)
        let bearing = Float(Tuning.doorBearingDegrees * .pi / 180)
        let direction = forward * cos(bearing) + right * sin(bearing)
        let distance = Float(Tuning.doorDistance)
        let floorY = position.y - Float(Tuning.cameraHeightAboveFloor)
        return SIMD3(position.x + direction.x * distance, floorY + 1.0, position.z + direction.y * distance)
    }

    // Which way to turn to face a flat direction: 0 = straight ahead, negative = left, positive = right.
    private func angle(toward flat: SIMD2<Float>, camera: simd_float4x4) -> Double {
        var forward = SIMD2<Float>(-camera.columns.2.x, -camera.columns.2.z)
        if simd_length(forward) < 0.01 { return 0 }
        forward = simd_normalize(forward)
        let right = SIMD2<Float>(-forward.y, forward.x)
        return Double(atan2(simd_dot(flat, right), simd_dot(flat, forward)))
    }

    // Moves `value` toward `target` a bit each frame, so changes glide instead of jumping.
    private func smoothed(_ value: Double, toward target: Double, _ dt: Double) -> Double {
        value + (target - value) * min(1, dt / 0.18)
    }

    // Converts a world position to a screen point. Returns nil if it is behind the tablet or off screen.
    private func screenHit(of world: SIMD3<Float>?, cameraPosition: SIMD3<Float>, camera: simd_float4x4) -> ScreenHit? {
        guard let world, !view.bounds.isEmpty else { return nil }
        let backward = SIMD3<Float>(camera.columns.2.x, camera.columns.2.y, camera.columns.2.z)
        let offset = world - cameraPosition
        guard simd_dot(offset, backward) < 0, let point = view.project(world) else { return nil }
        // Keep a margin so a flame that is only half visible still counts as "on screen".
        let area = view.bounds.insetBy(dx: -200, dy: -200)
        guard area.contains(point) else { return nil }
        return ScreenHit(point: point, distance: simd_length(offset))
    }
}

// Puts the AR camera view into SwiftUI.
struct DemoCamera: UIViewRepresentable {
    let ar: DemoAR
    func makeUIView(context: Context) -> ARView { ar.view }
    func updateUIView(_ uiView: ARView, context: Context) {}
}
