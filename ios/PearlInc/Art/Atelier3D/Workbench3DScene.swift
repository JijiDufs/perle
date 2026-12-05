import RealityKit
import SwiftUI

/// L'établi de sertissage de Rose, en vrai volume (RealityKit, comme l'écrin et la Maison) : une presse de joaillier
/// en noyer et laiton, deux plateaux de velours autour d'une charnière. Les perles attendent sur le plateau du fond,
/// la monture sur celui de devant ; le plateau du fond se rabat sur l'autre (`closure` 0…1) et chaque perle tombe
/// à sa place : les perles sont rangées en miroir des emplacements de la monture (`CreationArt.slots`).
/// Sur le pli de l'iPhone Duo, la presse est vue de dessus, charnière sur le pli : c'est le téléphone qui la referme.
/// Aucune règle de jeu ici : la scène montre une fermeture et un bijou, c'est tout.
/// Où tombent, dans la vue, les emplacements de la presse ouverte (pour y glisser les perles et la monture).
struct Workbench3DLayout: Equatable {
    var slots: [CGPoint] = []
    var slotRadii: [Double] = []
    var mount = CGPoint.zero
    var mountRadius = 0.0
}

@MainActor final class Workbench3DScene {
    enum Viewpoint { case thumb, fold, foldAcross }

    /// Dernière mise en place signalée à la vue (voir `Workbench3DView`).
    var reported = Workbench3DLayout()

    // Proportions : un plateau fait `W` de large (x) et `D` de profondeur (z) ; la charnière est l'axe x, en z = 0.
    nonisolated static let W: Float = 1, D: Float = 0.92, T: Float = 0.08
    /// Hauteur de l'axe de la charnière au-dessus des plateaux, jeu entre un plateau et l'axe.
    nonisolated static let lift: Float = 0.045, gap: Float = 0.014
    /// Demi-côté du carré où tient le bijou, au milieu d'un plateau.
    nonisolated static let pad: Float = 0.37
    /// Caméra de l'iPhone classique : hauteur au-dessus de l'horizon, distance.
    nonisolated static let elevation = 56.0, distance: Float = 6
    private static var padCenter: Float { gap + D / 2 }

    private let root = AnchorEntity(world: .zero)
    private let pivot = Entity()
    private let pearls = Entity()
    private let jewel = ModelEntity()
    private let tools = Entity()
    private let seam = PointLight()
    private let spool = Entity()
    private let camera = PerspectiveCamera()
    private var lookKey = "", viewKey = ""
    // La caméra, pour dire où tombent les emplacements à l'écran (glisser-déposer).
    private var eye = SIMD3<Float>(0, 6, 0), right = SIMD3<Float>(1, 0, 0), up = SIMD3<Float>(0, 0, -1), forward = SIMD3<Float>(0, -1, 0)
    private var halfHeight: Float = 1
    /// Emplacements des perles sur le plateau du fond (repère de la presse ouverte), et leur rayon.
    private var seats: [(at: SIMD3<Float>, r: Float)] = []

    func install(in view: ARView) {
        let W = Self.W, D = Self.D, T = Self.T, lift = Self.lift, gap = Self.gap, mid = Self.padCenter
        let wood = Self.wood("#6b432b"), brass = Self.metal("#d4ab58"), plate = Self.metal("#d4ab58", rough: 0.45, metallic: 0.7)

        // Le plateau de l'établi, et un sous-main de cuir vert sous la presse.
        root.addChild(Self.plane(width: 7, depth: 7, at: [0, 0, 0], Self.skin(Self.planks, tint: "#6e4a30", rough: 0.62, tile: 2.4)))
        root.addChild(Self.plane(width: 1.56, depth: 2.56, at: [0, 0.004, 0], Self.skin(Self.mat, rough: 0.7)))

        // Plateau de devant (fixe) : la monture.
        box(root, [0, T / 2, mid], [W, T, D], wood, radius: 0.014)
        root.addChild(Self.plane(width: W - 0.12, depth: D - 0.12, at: [0, T + 0.0012, mid], Self.skin(Self.velvet, rough: 0.95)))
        box(root, [0, T / 2, gap + D + 0.007], [0.13, 0.05, 0.016], brass, radius: 0.004)
        jewel.position = [0, T + 0.004, mid]
        root.addChild(jewel)
        root.addChild(spool)

        // Plateau du fond : il tourne autour de la charnière et vient se coucher sur l'autre, dessous en l'air.
        pivot.position = [0, T + lift, 0]
        box(pivot, [0, -lift - T / 2, -mid], [W, T, D], wood, radius: 0.014)
        pivot.addChild(Self.plane(width: W - 0.12, depth: D - 0.12, at: [0, -lift + 0.0012, -mid], Self.skin(Self.velvet, rough: 0.95)))
        // Le dessous, doré au petit fer : il se lit à l'endroit une fois la presse refermée.
        let tooling = Self.plane(width: W - 0.1, depth: D - 0.1, at: [0, -lift - T - 0.0012, -mid], Self.skin(Self.tooling, rough: 0.5, cutout: true))
        tooling.orientation = simd_quatf(angle: .pi, axis: [1, 0, 0])
        pivot.addChild(tooling)
        box(pivot, [0, -lift - T / 2, -(gap + D + 0.007)], [0.13, 0.05, 0.016], brass, radius: 0.004)
        pivot.addChild(pearls)
        root.addChild(pivot)

        // Charnières de laiton : un nœud sur l'axe, une paumelle sur chaque plateau.
        for x in [-0.3, 0.3] as [Float] {
            rod(root, [x - 0.11, T + lift, 0], [x + 0.11, T + lift, 0], r: 0.04, brass)
            box(root, [x, T + 0.003, gap + 0.05], [0.2, 0.006, 0.075], plate)
            box(pivot, [x, -lift + 0.003, -(gap + 0.05)], [0.2, 0.006, 0.075], plate)
        }

        // Lumière de l'atelier : la lampe d'établi, en haut à gauche ; une lumière douce en face.
        let lamp = DirectionalLight()
        lamp.light = DirectionalLightComponent(color: UIColor(red: 1, green: 0.93, blue: 0.8, alpha: 1), intensity: 2100)
        lamp.shadow = DirectionalLightComponent.Shadow(maximumDistance: 9, depthBias: 1.5)
        lamp.look(at: .zero, from: [-1.5, 2.2, 0.9], relativeTo: nil)
        // Le rond de lumière de la lampe sur la presse : les bords de l'établi restent dans la pénombre.
        let pool = PointLight()
        pool.light = PointLightComponent(color: UIColor(red: 1, green: 0.88, blue: 0.68, alpha: 1), intensity: 60000, attenuationRadius: 3.2)
        pool.position = [-0.35, 1.5, -0.1]
        root.addChild(pool)
        root.addChild(lamp)
        let fill = DirectionalLight()
        fill.light = DirectionalLightComponent(color: UIColor(red: 0.8, green: 0.86, blue: 1, alpha: 1), intensity: 700)
        fill.look(at: .zero, from: [1.5, 1.2, 2], relativeTo: nil)
        root.addChild(fill)
        // La lueur des perles, qui filtre entre les plateaux quand ils se rejoignent.
        seam.position = [0, T + lift, D * 0.55]
        root.addChild(seam)

        root.addChild(tools)
        root.addChild(camera)
        view.scene.addAnchor(root)
        view.environment.background = .color(UIColor(red: 0.1, green: 0.07, blue: 0.05, alpha: 1))
        view.environment.lighting.intensityExponent = -0.8
    }

    /// `closure` : 0 ouverte, 1 refermée. `look.pearls` : une perle par emplacement ; `placed` dit lesquelles sont posées
    /// (nil : toutes). `mount` : la monture est posée. `done` : le bijou est serti (les perles sont dans la monture).
    /// `area` : où tenir la presse dans la vue (nil : toute la vue).
    func update(closure: Double, look: CreationArt.Look, placed: [Bool]? = nil, mount: Bool = true, done: Bool, view: Viewpoint, size: CGSize,
                area: CGRect? = nil) {
        let area = area ?? CGRect(origin: .zero, size: size)
        let key = "\(view)|\(Int(size.width))x\(Int(size.height))|\(Int(area.minX)),\(Int(area.minY)),\(Int(area.width)),\(Int(area.height))"
        if key != viewKey {
            viewKey = key
            aim(view, size: size, area: area)
            furnish(view)
            lookKey = ""
        }
        let k = Float(min(1, max(0, closure)))
        // Sur le pli du Duo, les deux plateaux restent à plat : le téléphone fait le geste.
        let onFold = view != .thumb
        pivot.orientation = simd_quatf(angle: onFold ? 0 : k * .pi, axis: [1, 0, 0])
        let glow = look.pearls.first?.glow ?? "#fff1d6"
        let rise = done ? 0 : smoothstep(0.55, 1, Double(k))
        seam.light = PointLightComponent(color: UIColor(Color(hex: glow)), intensity: Float(rise) * 60000, attenuationRadius: 2.5)

        let placed = placed ?? look.pearls.map { _ in true }
        let next = look.key + (done ? "|serti" : "|\(placed)|\(mount)")
        guard next != lookKey else { return }
        lookKey = next
        dress(look, placed: placed, mount: mount, done: done, view: view)
    }

    /// Où tombent, dans la vue, les emplacements des perles, le plateau de la monture et le bijou (presse ouverte).
    func layout(size: CGSize) -> Workbench3DLayout {
        let f = Float(size.height) / 2 / halfHeight * Self.distance
        func project(_ p: SIMD3<Float>) -> CGPoint {
            let d = p - eye, z = max(0.01, simd_dot(d, forward))
            return CGPoint(x: Double(Float(size.width) / 2 + f * simd_dot(d, right) / z), y: Double(Float(size.height) / 2 - f * simd_dot(d, up) / z))
        }
        let scale = Double(f / Self.distance)
        let mountAt = SIMD3<Float>(0, Self.T, Self.padCenter)
        return Workbench3DLayout(slots: seats.map { project(pivot.position + $0.at) }, slotRadii: seats.map { Double($0.r) * scale },
                                 mount: project(mountAt), mountRadius: Double(Self.pad) * scale)
    }

    // MARK: - Le bijou et les perles

    private func dress(_ look: CreationArt.Look, placed: [Bool], mount: Bool, done: Bool, view: Viewpoint) {
        let S = Self.pad, mid = Self.padCenter, lift = Self.lift
        // Sens de l'image posée sur le plateau de devant : sa droite et son haut, dans le plan de l'établi.
        // De dessus avec le pli vertical, le haut de l'écran est +x et sa droite +z.
        let right: SIMD3<Float> = view == .fold ? [0, 0, 1] : [1, 0, 0]
        let up: SIMD3<Float> = view == .fold ? [1, 0, 0] : [0, 0, -1]

        var material = UnlitMaterial()
        // Avant le sertissage : le modèle à suivre, estompé ; il s'affirme quand la monture est posée.
        if let texture = Self.jewelTexture(look, pearls: done, modelAlpha: mount ? 0.62 : 0.28) { material.color = .init(tint: .white, texture: .init(texture)) }
        material.blending = .transparent(opacity: 1.0)
        material.opacityThreshold = 0.02
        jewel.model = ModelComponent(mesh: .generatePlane(width: S * 2, depth: S * 2), materials: [material])
        jewel.orientation = simd_quatf(angle: view == .fold ? -.pi / 2 : 0, axis: [0, 1, 0])

        // La monture posée : une bobine de son métal, dans le coin du plateau de devant.
        Array(spool.children).forEach { $0.removeFromParent() }
        if mount && !done {
            spool.position = SIMD3<Float>(0, Self.T, mid) + right * 0.37 - up * 0.33
            for (y, r, h, material) in [(0.006, 0.062, 0.012, Self.wood("#a37248")), (0.05, 0.045, 0.076, Self.metal(look.metal, rough: 0.4)),
                                        (0.094, 0.062, 0.012, Self.wood("#a37248"))] as [(Float, Float, Float, PhysicallyBasedMaterial)] {
                let part = ModelEntity(mesh: .generateCylinder(height: h, radius: r), materials: [material])
                part.position.y = y
                spool.addChild(part)
            }
        }

        Array(pearls.children).forEach { $0.removeFromParent() }
        seats = []
        let brass = Self.metal("#d4ab58", rough: 0.45, metallic: 0.7)
        for (i, slot) in CreationArt.slots(look).enumerated() {
            // L'emplacement sur la monture, puis son reflet de l'autre côté de la charnière.
            let onMount = SIMD3<Float>(0, 0, mid) + right * Float(slot.x) * S - up * Float(slot.y) * S
            let r = Float(slot.r) * S * 0.95
            let seat = SIMD3<Float>(onMount.x, -lift, -onMount.z)
            // Un godet de laiton sous chaque perle : il reste, vide, après le sertissage.
            let cup = ModelEntity(mesh: .generateCylinder(height: 0.008, radius: r * 0.62), materials: [brass])
            cup.position = seat + [0, 0.005, 0]
            pearls.addChild(cup)
            seats.append((seat + [0, r * 0.6, 0], r))
            guard !done, i < look.pearls.count, i < placed.count, placed[i] else { continue }
            let pearl = look.pearls[i]
            let entity = ModelEntity(mesh: Self.pearlMesh(pearl.shape ?? "ronde"), materials: [Self.nacre(pearl)])
            entity.scale = SIMD3<Float>(repeating: r)
            // La pointe d'une goutte regarde le haut de l'image, vu en miroir de ce côté-ci.
            entity.orientation = simd_quatf(from: [0, 1, 0], to: simd_normalize([up.x, 0, -up.z]))
            entity.position = seat + [0, r * (pearl.shape == "bouton" ? 0.5 : 0.82), 0]
            pearls.addChild(entity)
        }
    }

    /// Les outils de Rose autour de la presse : dans les coins de l'écran, hors du geste.
    private func furnish(_ view: Viewpoint) {
        Array(tools.children).forEach { $0.removeFromParent() }
        // Placés pour l'iPhone tenu droit (au fond et devant) ; sur le pli vertical, au-dessus et au-dessous.
        func place(_ x: Float, _ z: Float) -> SIMD3<Float> { view == .fold ? [-z * 0.6, 0.004, x * 2.1] : [x, 0.004, z] }
        let turn = simd_quatf(angle: view == .fold ? -.pi / 2 : 0, axis: [0, 1, 0])
        let brass = Self.metal("#d4ab58", rough: 0.4, metallic: 0.75), steel = Self.metal("#aab2ba", rough: 0.3)

        // Coupelle de laiton et ses perles en attente.
        let dish = Entity()
        dish.position = place(-0.44, -1.36)
        let bowl = ModelEntity(mesh: .generateCylinder(height: 0.03, radius: 0.17), materials: [brass])
        bowl.position.y = 0.015
        dish.addChild(bowl)
        let inside = ModelEntity(mesh: .generateCylinder(height: 0.004, radius: 0.15), materials: [Self.skin(Self.velvet, rough: 0.95)])
        inside.position.y = 0.031
        dish.addChild(inside)
        for (x, z, r, hex) in [(-0.06, -0.03, 0.045, "#b9b2aa"), (0.04, -0.06, 0.04, "#c9a3a4"), (0.05, 0.04, 0.05, "#b9b2aa"),
                               (-0.04, 0.06, 0.036, "#aba396"), (-0.005, 0.0, 0.03, "#c9a3a4")] as [(Float, Float, Float, String)] {
            let ball = ModelEntity(mesh: Self.pearlMesh("ronde"), materials: [Self.nacre(hex: hex)])
            ball.scale = SIMD3<Float>(repeating: r)
            ball.position = [x, 0.033 + r, z]
            dish.addChild(ball)
        }
        tools.addChild(dish)

        // Bobine de fil d'or.
        let spool = Entity()
        spool.position = place(0.46, -1.32)
        for (y, r, h, material) in [(0.008, 0.085, 0.016, Self.wood("#a37248")), (0.07, 0.062, 0.11, Self.metal("#e3b54d", rough: 0.42)),
                                    (0.132, 0.085, 0.016, Self.wood("#a37248"))] as [(Float, Float, Float, PhysicallyBasedMaterial)] {
            let part = ModelEntity(mesh: .generateCylinder(height: h, radius: r), materials: [material])
            part.position.y = y
            spool.addChild(part)
        }
        tools.addChild(spool)

        // Loupe : cercle de laiton, verre, manche de bois.
        let loupe = Entity()
        loupe.position = place(-0.4, 1.32)
        loupe.orientation = turn * simd_quatf(angle: 0.5, axis: [0, 1, 0])
        let ring = ModelEntity(mesh: .generateCylinder(height: 0.028, radius: 0.15), materials: [brass])
        ring.position.y = 0.014
        loupe.addChild(ring)
        // Le verre : clair et très lisse (un vrai verre transparent se lisait mal sur le cuir).
        var glass = PhysicallyBasedMaterial()
        glass.baseColor = .init(tint: UIColor(red: 0.62, green: 0.76, blue: 0.78, alpha: 1))
        glass.roughness = 0.05
        glass.clearcoat = 1.0
        let lens = ModelEntity(mesh: .generateCylinder(height: 0.03, radius: 0.13), materials: [glass])
        lens.position.y = 0.015
        loupe.addChild(lens)
        rod(loupe, [0.15, 0.02, 0], [0.42, 0.02, 0], r: 0.024, Self.wood("#5d3a25"))
        tools.addChild(loupe)

        // Brucelles d'acier, en V.
        let tweezers = Entity()
        tweezers.position = place(0.36, 1.3)
        tweezers.orientation = turn * simd_quatf(angle: -0.6, axis: [0, 1, 0])
        for side in [-1, 1] as [Float] {
            let arm = ModelEntity(mesh: .generateBox(width: 0.44, height: 0.012, depth: 0.026, cornerRadius: 0.005), materials: [steel])
            arm.position = [0, 0.008, side * 0.026]
            arm.orientation = simd_quatf(angle: side * 0.11, axis: [0, 1, 0])
            tweezers.addChild(arm)
        }
        tools.addChild(tweezers)
    }

    // MARK: - Caméra

    /// Cadre la presse dans `area` : charnière au milieu de la zone, la presse aussi grande qu'elle y tient.
    private func aim(_ view: Viewpoint, size: CGSize, area: CGRect) {
        let distance = Self.distance, height = Float(max(1, size.height))
        let toCamera: SIMD3<Float>
        // Demi-étendue de la presse à l'écran, en unités : en largeur et en hauteur (de quoi voir le plateau se lever).
        let spanX: Float, spanY: Float
        switch view {
        case .thumb:
            let e = Float(Self.elevation * .pi / 180)
            toCamera = [0, sin(e), cos(e)]
            right = [1, 0, 0]
            (spanX, spanY) = (0.5 / 0.84, 1.02)
        case .fold:
            // À la verticale, charnière sur le pli vertical : le plateau des perles à gauche, la monture à droite.
            toCamera = [0, 1, 0]
            right = [0, 0, 1]
            (spanX, spanY) = ((Self.D + 0.03) / 0.94, 0.5 / 0.8)
        case .foldAcross:
            toCamera = [0, 1, 0]
            right = [1, 0, 0]
            (spanX, spanY) = (0.5 / 0.8, (Self.D + 0.03) / 0.94)
        }
        forward = -toCamera
        up = view == .thumb ? simd_cross(toCamera, right) : (view == .fold ? [1, 0, 0] : [0, 0, -1])
        // Demi-hauteur visible de la vue entière, pour que la presse remplisse `area`.
        halfHeight = max(spanX * height / Float(max(1, area.width)), spanY * height / Float(max(1, area.height)))
        let perPoint = 2 * halfHeight / height
        let target = SIMD3<Float>(0, Self.T, 0) - right * Float(area.midX - size.width / 2) * perPoint + up * Float(area.midY - size.height / 2) * perPoint
        eye = target + toCamera * distance
        camera.look(at: target, from: eye, upVector: up, relativeTo: nil)
        camera.camera.fieldOfViewInDegrees = 2 * atan(halfHeight / distance) * 180 / .pi
    }

    // MARK: - Volumes

    @discardableResult
    private func box(_ parent: Entity, _ center: SIMD3<Float>, _ size: SIMD3<Float>, _ material: any RealityKit.Material, radius: Float = 0) -> ModelEntity {
        let entity = ModelEntity(mesh: .generateBox(width: size.x, height: size.y, depth: size.z, cornerRadius: radius), materials: [material])
        entity.position = center
        parent.addChild(entity)
        return entity
    }

    /// Tige ronde entre deux points.
    private func rod(_ parent: Entity, _ a: SIMD3<Float>, _ b: SIMD3<Float>, r: Float, _ material: any RealityKit.Material) {
        let d = b - a, length = max(0.0001, simd_length(d))
        let entity = ModelEntity(mesh: .generateCylinder(height: length, radius: r), materials: [material])
        entity.position = (a + b) / 2
        entity.orientation = simd_quatf(from: [0, 1, 0], to: d / length)
        parent.addChild(entity)
    }

    private static func plane(width: Float, depth: Float, at: SIMD3<Float>, _ material: any RealityKit.Material) -> ModelEntity {
        let entity = ModelEntity(mesh: .generatePlane(width: width, depth: depth), materials: [material])
        entity.position = at
        return entity
    }

    private static var meshes: [String: MeshResource] = [:]

    /// Une perle de rayon 1 dans sa forme (ronde, presque ronde, bouton, goutte, cerclée, baroque), pointe vers +y.
    static func pearlMesh(_ shape: String) -> MeshResource {
        if let mesh = meshes[shape] { return mesh }
        func point(_ u: Float, _ v: Float) -> SIMD3<Float> {
            let t = v * .pi, phi = u * 2 * .pi
            var radial: Float = 1, axial: Float = 1
            switch shape {
            case "presque-ronde": axial = 0.93
            case "bouton": axial = 0.6
            case "goutte":
                let k = max(0, cos(t))
                radial = 1 - 0.5 * pow(k, 1.5)
                axial = 1 + 0.5 * k
            case "cerclee":
                radial = 1 + 0.035 * cos(t * 8)
                axial = 1.06
            case "baroque":
                radial = 1 + 0.11 * sin(2.3 * t + 0.7) * sin(phi * 2 + 1.1) + 0.06 * sin(phi * 3 + t * 2)
                axial = 0.92 + 0.06 * sin(phi + 0.4) * sin(t)
            default: break
            }
            return [sin(t) * cos(phi) * radial, cos(t) * axial, sin(t) * sin(phi) * radial]
        }
        let nu = 48, nv = 28, e: Float = 0.002
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = [], indices: [UInt32] = []
        for j in 0...nv {
            for i in 0...nu {
                let u = Float(i) / Float(nu), v = Float(j) / Float(nv)
                let p = point(u, v)
                positions.append(p)
                let n = simd_cross(point(u + e, v) - point(u - e, v), point(u, min(1, v + e)) - point(u, max(0, v - e)))
                normals.append(simd_length(n) > 1e-7 ? simd_normalize(n) : [0, j == 0 ? 1 : -1, 0])
            }
        }
        for j in 0..<nv {
            for i in 0..<nu {
                let a = UInt32(j * (nu + 1) + i), b = a + 1, c = a + UInt32(nu + 1), d = c + 1
                indices += [a, b, c, b, d, c]
            }
        }
        var descriptor = MeshDescriptor(name: "perle-\(shape)")
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.normals = MeshBuffers.Normals(normals)
        descriptor.primitives = .triangles(indices)
        let mesh = (try? MeshResource.generate(from: [descriptor])) ?? .generateSphere(radius: 1)
        meshes[shape] = mesh
        return mesh
    }

    // MARK: - Matières

    /// La nacre d'une perle : sa couleur teintée par son reflet (25 %, comme `pearlTint`), très lisse sous un vernis.
    private static func nacre(_ pearl: PearlLook) -> PhysicallyBasedMaterial {
        var base = CSSColor(pearl.color)
        if let tone = pearl.overtoneColor { base = base.mix(CSSColor(tone), 0.25) }
        // Un peu sous le blanc : sous la lampe, une perle claire garde son modelé au lieu de brûler.
        base = base.mix(CSSColor("#000000"), 0.3)
        return nacre(hex: String(format: "#%02x%02x%02x", Int(base.r), Int(base.g), Int(base.b)))
    }

    private static func nacre(hex: String) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: UIColor(Color(hex: hex)))
        material.roughness = 0.24
        material.clearcoat = 1.0
        material.clearcoatRoughness = 0.08
        return material
    }

    private static func metal(_ hex: String, rough: Float = 0.26, metallic: Float = 1) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: UIColor(Color(hex: hex)))
        material.metallic = .init(scale: metallic)
        material.roughness = .init(scale: rough)
        return material
    }

    /// Bois verni : un veinage presque blanc, teinté.
    private static func wood(_ hex: String) -> PhysicallyBasedMaterial {
        var material = skin(grain, tint: hex, rough: 0.42)
        material.clearcoat = 0.5
        material.clearcoatRoughness = 0.25
        return material
    }

    private static func skin(_ texture: TextureResource?, tint: String = "#ffffff", rough: Float, tile: Float = 1, cutout: Bool = false) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: UIColor(Color(hex: tint)), texture: texture.map { .init($0) })
        material.roughness = .init(scale: rough)
        if tile != 1 { material.textureCoordinateTransform = .init(scale: [tile, tile]) }
        if cutout {
            material.blending = .transparent(opacity: 1.0)
            material.opacityThreshold = 0.02
        }
        return material
    }

    // MARK: - Images dessinées par code

    /// La création posée sur le plateau : la monture seule, ou le bijou serti avec ses perles ; une ombre douce dessous.
    private static func jewelTexture(_ look: CreationArt.Look, pearls: Bool, modelAlpha: Double) -> TextureResource? {
        let px = 768.0
        let renderer = ImageRenderer(content: Canvas { context, _ in
            var shaded = context
            shaded.addFilter(.shadow(color: .black.opacity(0.5), radius: px * 0.012, x: px * 0.008, y: px * 0.016))
            shaded.drawLayer { layer in
                let c = Canvas2D(layer)
                c.translate(px / 2, px / 2)
                c.scale(px / 2 * 0.95, px / 2 * 0.95)
                CreationArt.draw(c, look, pearls: pearls, modelAlpha: modelAlpha)
            }
        }.frame(width: px, height: px))
        renderer.scale = 1
        renderer.isOpaque = false
        guard let image = renderer.cgImage.flatMap(House3DScene.straightAlpha) else { return nil }
        return try? TextureResource.generate(from: image, options: .init(semantic: .color))
    }

    private static func seeded(_ seed: Int64) -> () -> Double {
        var s = seed
        return {
            s = (s * 16807) % 2_147_483_647
            return Double(s) / 2_147_483_647
        }
    }

    /// Veinage du bois, au fil de x.
    private static let grain = House3DScene.texture("etabli-veinage", 512, 512) { c in
        let rand = seeded(11)
        c.fillStyle = "#e9e4dc"
        c.fillRect(0, 0, 512, 512)
        for _ in 0..<260 {
            let y = rand() * 512, light = rand() > 0.7
            c.fillStyle = light ? "rgba(255,255,255,\(0.1 + rand() * 0.15))" : "rgba(60,40,25,\(0.05 + rand() * 0.12))"
            c.fillRect(rand() * 512 - 200, y, 150 + rand() * 500, 0.8 + rand() * 2.2)
        }
    }

    /// Planches du plateau de l'établi : quatre lames, joints sombres, veines.
    private static let planks = House3DScene.texture("etabli-planches", 512, 512) { c in
        let rand = seeded(5)
        let rows = 4, h = 512.0 / 4
        for row in 0..<rows {
            let y = Double(row) * h, v = 200 + rand() * 40
            c.fillStyle = "rgb(\(v.rounded()),\((v * 0.98).rounded()),\((v * 0.95).rounded()))"
            c.fillRect(0, y, 512, h)
            for _ in 0..<60 {
                c.fillStyle = "rgba(50,32,20,\(0.05 + rand() * 0.1))"
                c.fillRect(rand() * 512 - 150, y + rand() * h, 100 + rand() * 400, 0.8 + rand() * 1.8)
            }
            c.fillStyle = "rgba(0,0,0,0.5)"
            c.fillRect(0, y + h - 3, 512, 3)
            c.fillStyle = "rgba(255,255,255,0.18)"
            c.fillRect(0, y, 512, 2)
        }
    }

    /// Velours bleu nuit du plateau, filet d'or.
    private static let velvet = House3DScene.texture("etabli-velours", 512, 512) { c in
        let g = c.createRadialGradient(256, 256, 0, 256, 256, 380)
        g.addColorStop(0, "#2a3a63")
        g.addColorStop(1, "#0e1630")
        c.fillStyle = g
        c.fillRect(0, 0, 512, 512)
        c.strokeStyle = JewelArt.goldGradient(c, 0, 0, 512, 512)
        c.lineWidth = 3
        c.beginPath()
        c.rect(14, 14, 484, 484)
        c.stroke()
    }

    /// Sous-main de cuir vert (la couleur de la lampe et des murs de l'atelier de Rose), double filet d'or.
    private static let mat = House3DScene.texture("etabli-sous-main", 600, 984) { c in
        let rand = seeded(23)
        let g = c.createLinearGradient(0, 0, 600, 984)
        g.addColorStop(0, "#2c5443")
        g.addColorStop(1, "#1c382d")
        c.fillStyle = g
        c.fillRect(0, 0, 600, 984)
        for _ in 0..<1400 {
            c.fillStyle = "rgba(0,0,0,\(0.04 + rand() * 0.07))"
            c.fillRect(rand() * 600, rand() * 984, 1.5, 1.5)
        }
        c.strokeStyle = JewelArt.goldGradient(c, 0, 0, 600, 984)
        c.lineWidth = 4
        c.beginPath()
        c.rect(20, 20, 560, 944)
        c.stroke()
        c.lineWidth = 1.5
        c.beginPath()
        c.rect(32, 32, 536, 920)
        c.stroke()
    }

    /// Dorure du dessous du plateau : double filet et l'enseigne de la Maison (fond transparent, sur le bois).
    private static let tooling = House3DScene.texture("etabli-dorure", 900, 820, opaque: false) { c in
        c.strokeStyle = JewelArt.goldGradient(c, 0, 0, 900, 820)
        c.lineWidth = 6
        c.beginPath()
        c.rect(36, 36, 828, 748)
        c.stroke()
        c.lineWidth = 2.5
        c.beginPath()
        c.rect(54, 54, 792, 712)
        c.stroke()
        c.fillStyle = JewelArt.goldGradient(c, 0, 0, 900, 820)
        c.beginPath()
        c.arc(450, 330, 26, 0, .pi * 2)
        c.fill()
        c.lineWidth = 3
        c.beginPath()
        c.ellipse(450, 330, 150, 64, 0, 0, .pi * 2)
        c.stroke()
        c.fillStyle = "#d9b25a"
        c.setFont(size: 58, weight: 600, serif: true)
        c.fillText("Maison Rose", 450, 470)
        c.setFont(size: 24, weight: 600, serif: false)
        c.fillText("P E R L E S   F I N E S", 450, 530)
    }
}
