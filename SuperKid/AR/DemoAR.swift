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
    /// Where each flame is on screen (nil = off screen). One entry per flame (Tuning.fireHeights).
    @Published private(set) var fireHits: [ScreenHit?] = Array(repeating: nil, count: Tuning.fireHeights.count)
    @Published private(set) var smokeHit: ScreenHit?
    @Published private(set) var outletHit: ScreenHit?   // the sparking plug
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
    @Published var simulatedOutletPoint = CGPoint(x: 700, y: 520)
    @Published var simulatedDrop = 0.0          // Simulator: slider for how low the child is
    @Published var simulatedDoorDistance = 3.0  // Simulator: slider for how far the door is

    private var timer: Timer?
    private var lastTimestamp: TimeInterval?
    private var fireWorlds: [SIMD3<Float>] = []     // empty = not placed yet; otherwise one per flame
    private var smokeWorld: SIMD3<Float>?
    private var outletWorld: SIMD3<Float>?
    private var outletYaw: Float?          // turn (around the up axis) that makes the plug lie flat on its wall; nil = face the tablet
    private var outletViewer: SIMD3<Float>?  // where the child stood when the stove was set (the wall search starts from here)
    private var outletRetryIn = 0.0          // seconds until the next wall search, while the plug has no wall yet
    private var doorWorld: SIMD3<Float>?
    private var standingY: Float?
    private var autoPlace = true        // false during the home scan: the child places the spots, not the fixed numbers
    private var lastCamera: simd_float4x4?

    // The virtual objects live inside the AR scene (RealityKit), so the LiDAR mesh can hide them behind real furniture.
    private let objectsRoot = AnchorEntity(world: .zero)
    private var fireEntities: [ModelEntity] = []
    private var smokeEntity: ModelEntity?
    private var outletEntity: ModelEntity?
    private var doorEntity: ModelEntity?
    private var doorClosedMaterial: UnlitMaterial?
    private var doorOpenMaterial: UnlitMaterial?
    private var wanted = (fire: false, smoke: false, outlet: false, door: false)

    override init() {
        super.init()
        view.renderOptions.insert(.disableMotionBlur)
        // Our AR objects are flat pictures and need no shadows. RealityKit's shadow pass
        // (MeshShadowGenerateMipmap) crashed the app on the iPad (crash logs Dec 5 and Dec 8), so it is turned off.
        view.renderOptions.insert(.disableGroundingShadows)
        // Simulator only: `-simDrop 0.4` starts with the child already crouched 0.4 m.
        simulatedDrop = UserDefaults.standard.double(forKey: "simDrop")
        // `-simDoor 1.0` starts with the door 1.0 m away.
        if UserDefaults.standard.object(forKey: "simDoor") != nil { simulatedDoorDistance = UserDefaults.standard.double(forKey: "simDoor") }
    }

    func start() {
        guard timer == nil else { return }
        fireWorlds = []
        smokeWorld = nil
        outletWorld = nil
        outletYaw = nil
        outletViewer = nil
        doorWorld = nil
        standingY = nil
        heightDrop = 0
        autoPlace = !Tuning.useHomeScan
        buildObjects()
        if !isSimulated {
            let configuration = ARWorldTrackingConfiguration()
            // Vertical planes too: they help find the wall for the sparking plug.
            configuration.planeDetection = [.horizontal, .vertical]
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
        fireHits = Array(repeating: nil, count: Tuning.fireHeights.count)
        smokeHit = nil
        outletHit = nil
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
                simulatedOutletPoint = viewCenter
            }
            isTracking = true
            // The Simulator has no room: the three flames sit at fixed offsets from one draggable point.
            let offsets = [CGSize.zero, CGSize(width: -560, height: -250), CGSize(width: -300, height: -420)]
            fireHits = Tuning.fireHeights.indices.map { i in
                ScreenHit(point: CGPoint(x: simulatedFirePoint.x + offsets[i % offsets.count].width,
                                         y: simulatedFirePoint.y + offsets[i % offsets.count].height), distance: 2)
            }
            smokeHit = ScreenHit(point: simulatedSmokePoint, distance: 2)
            outletHit = ScreenHit(point: simulatedOutletPoint, distance: 2)
            heightDrop = smoothed(heightDrop, toward: simulatedDrop, dt)
            doorHit = ScreenHit(point: CGPoint(x: 260, y: 470), distance: Float(simulatedDoorDistance))
            doorDistance = simulatedDoorDistance
            doorAngle = -0.5
            onFrame?(dt)
            return
        }

        guard let frame = view.session.currentFrame, case .normal = frame.camera.trackingState else {
            if isTracking { isTracking = false }
            fireHits = Array(repeating: nil, count: Tuning.fireHeights.count)
            smokeHit = nil
            outletHit = nil
            doorHit = nil
            // Keep the game ticking even when the camera is not tracking (for example on the 911 call
            // screen, where the camera is not shown). The microphone steps need these ticks.
            onFrame?(dt)
            return
        }
        if !isTracking { isTracking = true }

        let camera = frame.camera.transform
        let cameraPosition = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
        lastCamera = camera
        if autoPlace { placeMissingSpots(camera) }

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

        fireHits = Tuning.fireHeights.indices.map { i in
            i < fireWorlds.count ? screenHit(of: fireWorlds[i], cameraPosition: cameraPosition, camera: camera) : nil
        }
        smokeHit = screenHit(of: smokeWorld, cameraPosition: cameraPosition, camera: camera)
        outletHit = screenHit(of: outletWorld, cameraPosition: cameraPosition, camera: camera)
        retryOutletWall(dt)
        syncObjects(cameraPosition: cameraPosition)
        onFrame?(dt)
    }

    // Puts the fire, smoke and door on the fixed spots (Tuning.swift), but only the ones the scan did not place.
    private func placeMissingSpots(_ camera: simd_float4x4) {
        let position = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
        if fireWorlds.isEmpty {
            let fire = firePosition(startingAt: camera)
            fireWorlds = spreadFires(main: fire, viewer: position)
            // The smoke floats straight above the fire, up near the ceiling.
            smokeWorld = SIMD3(fire.x, position.y + Float(Tuning.smokeAboveCamera), fire.z)
            outletWorld = outletPosition(stove: fire, viewer: position)
        }
        if doorWorld == nil { doorWorld = doorPosition(startingAt: camera) }
    }

    // MARK: Virtual objects (fire, smoke, door)

    /// Which objects are shown right now. Called by the mission when the step changes.
    func showObjects(fire: Bool, smoke: Bool, outlet: Bool, door: Bool) {
        wanted = (fire, smoke, outlet, door)
        fireEntities.forEach { $0.isEnabled = fire }
        smokeEntity?.isEnabled = smoke
        outletEntity?.isEnabled = outlet
        doorEntity?.isEnabled = door
    }

    /// The door swings open: it narrows like a leaf turning away, then the open-door picture (warm light, EXIT sign) appears.
    func setDoorOpen(_ open: Bool) {
        guard let door = doorEntity else { return }
        if !open {
            door.model?.materials = [doorClosedMaterial ?? UnlitMaterial()]
            door.scale = [1, 1, 1]
            return
        }
        var narrow = door.transform
        narrow.scale.x = 0.12
        door.move(to: narrow, relativeTo: door.parent, duration: Tuning.doorOpenSeconds * 0.5)
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(Tuning.doorOpenSeconds * 0.5))
            guard let door = self?.doorEntity else { return }
            if let open = self?.doorOpenMaterial { door.model?.materials = [open] }
            var wide = door.transform
            wide.scale.x = 1
            door.move(to: wide, relativeTo: door.parent, duration: Tuning.doorOpenSeconds * 0.4)
        }
    }

    // Makes the three flat pictures once. They are plain RealityKit planes with the Figma art as texture.
    private func buildObjects() {
        guard !isSimulated, fireEntities.isEmpty else { return }
        view.scene.addAnchor(objectsRoot)
        // With LiDAR, real surfaces (sofa, table, wall) hide the virtual objects behind them.
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            view.environment.sceneUnderstanding.options.insert(.occlusion)
            // Collision lets a ray hit the LiDAR mesh itself (real walls), used to put the sparking plug on a wall.
            view.environment.sceneUnderstanding.options.insert(.collision)
        }

        // Real-world size: flames are 0.16 to 0.26 m tall (Tuning.fireHeights), the smoke cloud 1.8 m wide, the door 2 m tall (doorway).
        if let texture = try? TextureResource.load(named: "fire") {
            fireEntities = Tuning.fireHeights.enumerated().map { index, height in
                plane(width: height * 160.195 / 179, height: height, texture: texture, name: "Fire \(index + 1)")
            }
        }
        let smokeWidth: CGFloat = 704
        let smokeHeight = smokeWidth * 509.546 / 1408
        let smokeArt = Image("smoke").resizable().scaledToFit()
            .frame(width: smokeWidth, height: smokeHeight)
            // Soft edges so it reads as a cloud, not a cut-out rectangle (same look as the 2D smoke sprite).
            .mask(EllipticalGradient(colors: [.black, .black, .clear], center: .center, startRadiusFraction: 0.35, endRadiusFraction: 0.5))
            .opacity(0.9)
        if let texture = renderedTexture(smokeArt, size: CGSize(width: smokeWidth, height: smokeHeight)) {
            smokeEntity = plane(width: 1.8, height: 1.8 * Float(smokeHeight / smokeWidth), texture: texture, name: "Smoke")
        }
        // The sparking plug: Figma "Group 148" (82 x 154.145), drawn from the SVG in the asset catalog.
        let outletSize = CGSize(width: 82 * 4, height: 154.145 * 4)
        let outletArt = Image("outlet_smoke").resizable().scaledToFit()
        if let texture = renderedTexture(outletArt, size: outletSize) {
            let height = Tuning.outletHeight
            outletEntity = plane(width: height * 82 / 154.145, height: height, texture: texture, name: "Plug")
        }
        // The door art is 373 x 795.7 design points; the 606.3-point doorway stands for 2 m.
        let metersPerPoint = 2.0 / Float(ExitDoorArt.doorwayHeight)
        let doorSize = CGSize(width: ExitDoorArt.width, height: ExitDoorArt.height)
        if let closed = renderedTexture(ExitDoorView(isOpen: false), size: doorSize),
           let open = renderedTexture(ExitDoorView(isOpen: true), size: doorSize) {
            let door = plane(width: Float(ExitDoorArt.width) * metersPerPoint, height: Float(ExitDoorArt.height) * metersPerPoint,
                             texture: closed, name: "Door")
            doorClosedMaterial = door.model?.materials.first as? UnlitMaterial
            doorOpenMaterial = textured(open)
            doorEntity = door
        }
        for entity in fireEntities + [smokeEntity, outletEntity, doorEntity].compactMap({ $0 }) { objectsRoot.addChild(entity) }
        showObjects(fire: wanted.fire, smoke: wanted.smoke, outlet: wanted.outlet, door: wanted.door)
    }

    private func textured(_ texture: TextureResource) -> UnlitMaterial {
        var material = UnlitMaterial()
        material.color = .init(tint: .white, texture: .init(texture))
        material.blending = .transparent(opacity: .init(floatLiteral: 1))   // the picture's see-through parts stay see-through
        return material
    }

    private func plane(width: Float, height: Float, texture: TextureResource, name: String) -> ModelEntity {
        let entity = ModelEntity(mesh: .generatePlane(width: width, height: height), materials: [textured(texture)])
        entity.name = name
        entity.isEnabled = false
        return entity
    }

    private func renderedTexture<V: View>(_ content: V, size: CGSize) -> TextureResource? {
        let renderer = ImageRenderer(content: content.frame(width: size.width, height: size.height))
        renderer.scale = 2
        guard let image = renderer.cgImage else { return nil }
        return try? TextureResource.generate(from: image, withName: nil, options: .init(semantic: .color))
    }

    // Every frame: put the pictures on their spots. All three always face the tablet.
    private func syncObjects(cameraPosition: SIMD3<Float>) {
        func faceTablet(_ entity: Entity) {
            let d = cameraPosition - entity.position
            if abs(d.x) + abs(d.z) > 0.01 { entity.orientation = simd_quatf(angle: atan2(d.x, d.z), axis: [0, 1, 0]) }
        }
        for (entity, world) in zip(fireEntities, fireWorlds) { entity.position = world; faceTablet(entity) }
        if let smokeWorld, let smokeEntity { smokeEntity.position = smokeWorld; faceTablet(smokeEntity) }
        if let outletWorld, let outletEntity {
            outletEntity.position = outletWorld
            // On a real wall the plug lies flat against it; with no wall found it just faces the tablet.
            if let outletYaw { outletEntity.orientation = simd_quatf(angle: outletYaw, axis: [0, 1, 0]) } else { faceTablet(outletEntity) }
        }
        if let doorWorld, let doorEntity {
            // The doorway's middle is on `doorWorld`; the picture's middle is a bit higher (the EXIT sign is on top).
            let lift = (Float(ExitDoorArt.doorwayCenterY) - Float(ExitDoorArt.height) / 2) * 2.0 / Float(ExitDoorArt.doorwayHeight)
            doorEntity.position = doorWorld + SIMD3(0, lift, 0)
            faceTablet(doorEntity)   // always faces the child: no wall perspective, so it never blends into the real door
        }
    }

    // MARK: Home scan

    /// The real-world spot in the middle of the screen (a raycast against the LiDAR mesh), or nil if there is none.
    func aimPoint() -> SIMD3<Float>? {
        guard !isSimulated, !view.bounds.isEmpty,
              let hit = view.raycast(from: viewCenter, allowing: .estimatedPlane, alignment: .any).first else { return nil }
        let t = hit.worldTransform.columns.3
        return SIMD3(t.x, t.y, t.z)
    }

    /// Shoots a ray from `origin` and returns where it first hits a real surface.
    private func rayHit(from origin: SIMD3<Float>, direction: SIMD3<Float>, alignment: ARRaycastQuery.TargetAlignment) -> SIMD3<Float>? {
        let query = ARRaycastQuery(origin: origin, direction: direction, allowing: .estimatedPlane, alignment: alignment)
        guard let hit = view.session.raycast(query).first else { return nil }
        let t = hit.worldTransform.columns.3
        return SIMD3(t.x, t.y, t.z)
    }

    private var cameraPosition: SIMD3<Float>? {
        guard let c = lastCamera else { return nil }
        return SIMD3(c.columns.3.x, c.columns.3.y, c.columns.3.z)
    }

    // A flat direction from `point` toward the tablet (so things can be pulled off the wall toward the child).
    private func flatDirection(from point: SIMD3<Float>, toward target: SIMD3<Float>?) -> SIMD3<Float> {
        guard let target else { return [0, 0, 0] }
        let flat = SIMD3<Float>(target.x - point.x, 0, target.z - point.z)
        return simd_length(flat) > 0.01 ? simd_normalize(flat) : [0, 0, 0]
    }

    /// The child pointed at the front door. The door picture goes there, standing on the real floor.
    func setDoor(at hit: SIMD3<Float>) {
        let toChild = flatDirection(from: hit, toward: cameraPosition)
        // Find the real floor under the door with a ray going down (started a little in front of the wall).
        var floorY = (cameraPosition?.y ?? hit.y + Float(Tuning.cameraHeightAboveFloor)) - Float(Tuning.cameraHeightAboveFloor)
        if let floor = rayHit(from: hit + toChild * 0.3, direction: [0, -1, 0], alignment: .horizontal),
           (0.3...2.5).contains(hit.y - floor.y) {
            floorY = floor.y
        }
        // The middle of the doorway is 1 m above the floor.
        doorWorld = SIMD3(hit.x + toChild.x * Tuning.doorSetBack, floorY + 1.0, hit.z + toChild.z * Tuning.doorSetBack)
    }

    // The other flames: from where the child stands, a ray goes out to the left / right and down a bit,
    // and the flame sits on the first real surface it hits (a counter, a cabinet, the floor). So they end up in the corners
    // of the kitchen around the stove. If a ray hits nothing, the flame hangs in the air at the stove's distance.
    private func spreadFires(main: SIMD3<Float>, viewer: SIMD3<Float>?) -> [SIMD3<Float>] {
        var flames = [main]
        let extra = Tuning.fireHeights.count - 1
        guard let viewer else {
            return flames + (0..<extra).map { main + SIMD3(Float($0 % 2 == 0 ? 1 : -1) * 0.8, 0, 0) }
        }
        let flat = SIMD3<Float>(main.x - viewer.x, 0, main.z - viewer.z)
        let forward = simd_length(flat) > 0.01 ? simd_normalize(flat) : SIMD3<Float>(0, 0, -1)
        let toChild = -forward
        for i in 0..<extra {
            let turn = Tuning.fireSpread[i % Tuning.fireSpread.count]
            let yaw = Float(turn.yaw * .pi / 180), pitch = Float(turn.pitch * .pi / 180)
            let sideways = SIMD3(forward.x * cos(yaw) - forward.z * sin(yaw), 0, forward.x * sin(yaw) + forward.z * cos(yaw))
            let direction = simd_normalize(SIMD3(sideways.x * cos(pitch), sin(pitch), sideways.z * cos(pitch)))
            if let hit = rayHit(from: viewer, direction: direction, alignment: .any),
               (0.8...6.0).contains(simd_distance(hit, viewer)) {
                flames.append(hit + SIMD3(0, Tuning.fireAboveSurface, 0) + toChild * Tuning.fireTowardChild)
            } else {
                flames.append(viewer + direction * max(simd_distance(main, viewer), 1.5))
            }
        }
        return flames
    }

    // The sparking plug must sit ON A WALL. From where the child stood when the stove was set, level rays (at plug height,
    // a bit above the stove) are shot to the side of the stove, starting at Tuning.outletSpread.yaw and then fanning out to
    // both sides. The first real wall they hit gets the plug, lying flat against it, 2 cm in front of it.
    // If no wall is found yet (the LiDAR has not seen it), the plug waits in the air and `retryOutletWall` keeps looking.
    private func outletPosition(stove: SIMD3<Float>, viewer: SIMD3<Float>?) -> SIMD3<Float> {
        outletYaw = nil
        outletViewer = viewer
        outletRetryIn = Tuning.outletRetrySeconds
        guard let viewer else { return stove + SIMD3(-0.8, 0.3, 0) }
        if let onWall = outletOnWall(stove: stove, viewer: viewer) { return onWall }
        let flat = SIMD3<Float>(stove.x - viewer.x, 0, stove.z - viewer.z)
        let forward = simd_length(flat) > 0.01 ? simd_normalize(flat) : SIMD3<Float>(0, 0, -1)
        let origin = SIMD3<Float>(viewer.x, stove.y + Tuning.outletAboveStove, viewer.z)
        return origin + turned(forward, degrees: Tuning.outletSpread.yaw) * max(simd_distance(stove, viewer), 1.5)
    }

    /// Looks for a wall for the plug. Returns the spot on the wall (and sets `outletYaw`), or nil if no wall is found.
    private func outletOnWall(stove: SIMD3<Float>, viewer: SIMD3<Float>) -> SIMD3<Float>? {
        let flat = SIMD3<Float>(stove.x - viewer.x, 0, stove.z - viewer.z)
        let forward = simd_length(flat) > 0.01 ? simd_normalize(flat) : SIMD3<Float>(0, 0, -1)
        let origin = SIMD3<Float>(viewer.x, stove.y + Tuning.outletAboveStove, viewer.z)
        // Try the wanted direction first, then 15, 30, ... degrees to either side of it.
        var turns: [Double] = [0]
        for step in 1...8 { turns += [Double(step) * 15, Double(step) * -15] }
        for turn in turns {
            let direction = turned(forward, degrees: Tuning.outletSpread.yaw + turn)
            guard let wall = wallHit(from: origin, direction: direction) else { continue }
            var normal = simd_normalize(SIMD3(wall.normal.x, 0, wall.normal.z))
            if simd_dot(normal, viewer - wall.point) < 0 { normal = -normal }   // the plug faces into the room
            outletYaw = atan2(normal.x, normal.z)
            return wall.point + normal * 0.02
        }
        return nil
    }

    /// While the plug still hangs in the air, look for a wall again now and then: the LiDAR mesh grows as the
    /// child looks around. Only while the plug is off screen, so it never jumps in front of the child.
    private func retryOutletWall(_ dt: Double) {
        guard outletYaw == nil, outletWorld != nil, outletHit == nil, !wanted.door,   // the plug is not needed after the fire steps
              let stove = fireWorlds.first, let viewer = outletViewer,
              let camera = lastCamera, let position = cameraPosition else { return }
        outletRetryIn -= dt
        guard outletRetryIn <= 0 else { return }
        outletRetryIn = Tuning.outletRetrySeconds
        guard let onWall = outletOnWall(stove: stove, viewer: viewer) else { return }
        if screenHit(of: onWall, cameraPosition: position, camera: camera) == nil {
            outletWorld = onWall
        } else {
            outletYaw = nil   // the new spot is on screen right now: do not move it in front of the child, try again later
        }
    }

    /// The first real wall a level ray hits: the LiDAR mesh first (most exact), then ARKit's wall planes.
    /// Only upright surfaces between 0.8 and 6 m away count.
    private func wallHit(from origin: SIMD3<Float>, direction: SIMD3<Float>) -> (point: SIMD3<Float>, normal: SIMD3<Float>)? {
        func isWall(_ point: SIMD3<Float>, _ normal: SIMD3<Float>) -> Bool {
            (0.8...6.0).contains(simd_distance(point, origin)) && abs(simd_normalize(normal).y) < 0.3
        }
        if let hit = view.scene.raycast(origin: origin, direction: direction, length: 6, query: .nearest,
                                        mask: .sceneUnderstanding).first {
            // The mesh hit something real. If it is not a wall (furniture too close, a person), do not look past it
            // with the plane rays below: a plug on a wall hidden behind that thing could not be seen.
            return isWall(hit.position, hit.normal) ? (hit.position, hit.normal) : nil
        }
        for target in [ARRaycastQuery.Target.existingPlaneGeometry, .estimatedPlane] {
            let query = ARRaycastQuery(origin: origin, direction: direction, allowing: target, alignment: .vertical)
            if let hit = view.session.raycast(query).first {
                let t = hit.worldTransform
                let point = SIMD3(t.columns.3.x, t.columns.3.y, t.columns.3.z)
                let normal = SIMD3(t.columns.1.x, t.columns.1.y, t.columns.1.z)   // a plane's y axis is its normal
                if isWall(point, normal) { return (point, normal) }
            }
        }
        return nil
    }

    /// `forward` turned around the up axis by `degrees` (negative = left).
    private func turned(_ forward: SIMD3<Float>, degrees: Double) -> SIMD3<Float> {
        let yaw = Float(degrees * .pi / 180)
        return SIMD3(forward.x * cos(yaw) - forward.z * sin(yaw), 0, forward.x * sin(yaw) + forward.z * cos(yaw))
    }

    /// The child pointed at the stove. The flame goes there, and the smoke goes up to the real ceiling above it.
    func setFire(at hit: SIMD3<Float>) {
        let toChild = flatDirection(from: hit, toward: cameraPosition)
        let flame = SIMD3(hit.x + toChild.x * Tuning.fireTowardChild,
                          hit.y + Tuning.fireAboveSurface,
                          hit.z + toChild.z * Tuning.fireTowardChild)
        fireWorlds = spreadFires(main: flame, viewer: cameraPosition)
        var smokeY = (cameraPosition?.y ?? flame.y) + Float(Tuning.smokeAboveCamera)
        if let ceiling = rayHit(from: flame + SIMD3(0, 0.3, 0), direction: [0, 1, 0], alignment: .horizontal),
           (0.8...3.5).contains(ceiling.y - flame.y) {
            smokeY = ceiling.y - Tuning.smokeBelowCeiling
        }
        smokeWorld = SIMD3(flame.x, smokeY, flame.z)
        outletWorld = outletPosition(stove: flame, viewer: cameraPosition)
    }

    /// The scan is over (or skipped). Anything the scan did not place goes to the fixed spots.
    func finishScan() { autoPlace = true }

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
