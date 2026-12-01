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

    /// Called on every update with the seconds since the last one.
    var onFrame: ((Double) -> Void)?

    /// The middle of the screen, where the target circle is drawn.
    var viewCenter: CGPoint { CGPoint(x: view.bounds.midX, y: view.bounds.midY) }

    /// True on the Simulator, where there is no AR camera. The fire then sits at a fixed spot
    /// that can be dragged with a finger, so the screens can still be tried without an iPad.
    let isSimulated = !ARWorldTrackingConfiguration.isSupported
    @Published var simulatedFirePoint = CGPoint(x: 1064, y: 666)
    @Published var simulatedSmokePoint = CGPoint(x: 300, y: 260)

    private var timer: Timer?
    private var lastTimestamp: TimeInterval?
    private var fireWorld: SIMD3<Float>?
    private var smokeWorld: SIMD3<Float>?

    override init() {
        super.init()
        view.renderOptions.insert(.disableMotionBlur)
    }

    func start() {
        guard timer == nil else { return }
        fireWorld = nil
        smokeWorld = nil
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
            onFrame?(dt)
            return
        }

        guard let frame = view.session.currentFrame, case .normal = frame.camera.trackingState else {
            if isTracking { isTracking = false }
            fireHit = nil
            smokeHit = nil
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
