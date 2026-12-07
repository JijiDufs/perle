import PearlCore
import RealityKit
import SwiftUI

/// Ce que la Maison montre (décidé par le Core) : aucune règle de jeu ici.
struct HouseLook: Equatable {
    /// Éléments restaurés par les lettres lues.
    var restored: Set<HouseFeature> = []
    /// Étape de la Maison (rang du joueur) : 0 cabane … 5 haute joaillerie.
    var stage = 0
    /// Couleur de la plus belle perle, posée dans la vitrine (nil : coussin vide).
    var showcaseHex: String?
    /// Une création mise en vitrine : le métal de sa monture, en anneau sous la perle (nil : la perle seule).
    var showcaseMetalHex: String?

    /// L'enseigne passe de « Maison Rose » à « Pearl Inc. » avec le salon (rang Joaillier).
    var pearlInc: Bool { stage >= 3 }
}

/// La Maison de Rose en maison de poupée, en vrai volume (RealityKit, comme l'huître et l'écrin) : sur pilotis au
/// bout du ponton, façade ôtée, vue de trois quarts. Tout est construit par code à partir de `HouseLook` : une pièce
/// dort (pénombre, draps, toiles d'araignée) ou vit (sa lampe s'allume pour de bon et déborde sur le ponton), la
/// Maison grandit avec l'étape. Le ciel, le lagon, les reflets et les halos sont dessinés en 2D autour de la scène
/// (`HouseBackdropArt`), avec la même caméra.
@MainActor final class House3DScene {
    // Proportions (1 ≈ la largeur d'une pièce), reprises de la maquette de la webapp (src/art/house.ts).
    nonisolated static let depth: Float = 0.66, wall: Float = 0.05, groundH: Float = 0.74, floorH: Float = 0.64, roofH: Float = 0.58
    nonisolated static let split: Float = 1.06, body: Float = 2, wingW: Float = 0.92
    /// Niveau de l'eau sous le ponton (le dessus du ponton est à 0).
    nonisolated static let waterY: Float = -0.5
    /// Caméra : hauteur au-dessus de l'horizon, côté (négatif : on voit le mur de gauche, la porte et la lanterne), champ.
    nonisolated static let elevation = 13.0, baseYaw = -27.0, fieldOfView = 40.0

    enum Kind: String, CaseIterable { case boutique, atelier, bureau, grenier, salon, musee }

    /// La pièce où se voit chaque élément restauré : la devanture de la boutique (porte, lanterne, enseigne, vitrine),
    /// l'établi, le bureau de Rose (fenêtre et carnet), le grenier (la boîte).
    static func room(for feature: HouseFeature) -> Kind {
        switch feature {
        case .door, .lantern, .sign, .vitrine, .boat: .boutique  // la barque est amarrée au ponton, devant la boutique
        case .workbench: .atelier
        case .notebook: .bureau
        case .box: .grenier
        }
    }

    struct Room {
        var kind: Kind
        var x: Float, y: Float, w: Float, h: Float
    }

    struct Plan {
        var rooms: [Room]
        /// Largeur totale, aile comprise.
        var width: Float
        /// Haut du dernier étage, sous le toit.
        var top: Float
        var wing: Bool, tower: Bool
        var roofTop: Float { top + House3DScene.roofH + (tower ? 0.95 : 0.3) }
    }

    /// Les pièces de chaque étape : l'étage à Perlier, le salon à Pearl Inc., l'aile du musée, puis la tour.
    static func plan(_ stage: Int) -> Plan {
        var rooms = [Room(kind: .boutique, x: 0, y: 0, w: split, h: groundH), Room(kind: .atelier, x: split, y: 0, w: body - split, h: groundH)]
        var top = groundH
        if stage >= 1 {
            rooms += [Room(kind: .bureau, x: 0, y: top, w: split, h: floorH), Room(kind: .grenier, x: split, y: top, w: body - split, h: floorH)]
            top += floorH
        }
        if stage >= 3 {
            rooms.append(Room(kind: .salon, x: 0, y: top, w: body, h: floorH))
            top += floorH
        }
        let wing = stage >= 4
        if wing { rooms.append(Room(kind: .musee, x: body, y: 0, w: wingW, h: groundH + floorH)) }
        return Plan(rooms: rooms, width: wing ? body + wingW + wall : body, top: top, wing: wing, tower: stage >= 5)
    }

    /// Une pièce vit quand sa lettre l'a rallumée ; le salon et le musée arrivent éclairés.
    static func isLit(_ kind: Kind, _ look: HouseLook) -> Bool {
        switch kind {
        case .boutique: look.restored.contains(.door)
        case .atelier: look.restored.contains(.workbench)
        case .bureau: look.restored.contains(.notebook)
        case .grenier: look.restored.contains(.box)
        case .salon, .musee: true
        }
    }

    /// Matières de la façade : cabane délavée, bois gris-vert, turquoise du lagon, puis ivoire, bleu nuit et or.
    struct Facade {
        var siding: String, roof: String, trim: String, door: String
        /// Le cadre de la coupe (là où la façade est ôtée).
        var cut: String
        var worn: Bool
    }

    static func facade(_ stage: Int) -> Facade {
        [Facade(siding: "#9a9284", roof: "#6a5a50", trim: "#b3a48c", door: "#c2604c", cut: "#b3a48c", worn: true),
         Facade(siding: "#8fa89f", roof: "#55666e", trim: "#e2d3b0", door: "#c2604c", cut: "#e2d3b0", worn: false),
         Facade(siding: "#49b0aa", roof: "#2f5a6c", trim: "#fff4dc", door: "#e0705a", cut: "#fff4dc", worn: false),
         Facade(siding: "#f3ebda", roof: "#27395a", trim: "#d8b25a", door: "#27395a", cut: "#fbf5e6", worn: false)][min(max(stage, 0), 3)]
    }

    private let root = AnchorEntity(world: .zero)
    var house = Entity()
    private let camera = PerspectiveCamera()
    private var look: HouseLook?
    private var viewKey = ""

    // État de la construction (lu par les extensions : pièces, extérieur).
    var parent = Entity()
    /// Pièce endormie : ses couleurs tirent vers la pénombre.
    var dim: Float = 0
    var lights: [HouseBackdropArt.Light] = []
    var pilings: [SIMD3<Float>] = []
    var chimney: SIMD3<Float>?

    // La caméra, pour projeter les points du monde à l'écran (décor 2D).
    private var eye = SIMD3<Float>(0, 0, 8), right = SIMD3<Float>(1, 0, 0), up = SIMD3<Float>(0, 1, 0), forward = SIMD3<Float>(0, 0, -1)
    private var distance: Float = 8
    /// Ce que la caméra cadre (la Maison, ou la pièce touchée), lissé d'une image à l'autre pour le zoom.
    private var frameLo = SIMD3<Float>(repeating: 0), frameHi = SIMD3<Float>(repeating: 0)
    private var framed = false
    private var lastFrameAt: Double?

    func install(in view: ARView) {
        // Fin de journée : le ciel éclaire doucement de face (ombres), le soleil couchant rase par l'arrière.
        let sky = DirectionalLight()
        sky.light = DirectionalLightComponent(color: UIColor(red: 0.74, green: 0.82, blue: 1, alpha: 1), intensity: 1100)
        sky.shadow = DirectionalLightComponent.Shadow(maximumDistance: 14, depthBias: 2)
        sky.look(at: [1, 0.5, -0.3], from: [-2.4, 4.2, 3.6], relativeTo: nil)
        root.addChild(sky)
        let sun = DirectionalLight()
        sun.light = DirectionalLightComponent(color: UIColor(red: 1, green: 0.6, blue: 0.38, alpha: 1), intensity: 2400)
        sun.look(at: [1, 0.5, -0.3], from: [5.5, 1.5, -4], relativeTo: nil)
        root.addChild(sun)
        root.addChild(camera)
        root.addChild(house)
        view.scene.addAnchor(root)
        view.environment.lighting.intensityExponent = -1.0
    }

    /// `yaw` : degrés ajoutés au point de vue (le joueur fait tourner la Maison du doigt). `focus` : la pièce dont on
    /// s'approche (nil : toute la Maison). `area` : où poser la Maison dans l'image (nil : le haut de l'écran).
    /// `time` (secondes) fait glisser la caméra vers son cadre ; nil = tout de suite (« Réduire les animations »).
    func update(look: HouseLook, yaw: Double = 0, focus: Kind? = nil, area: CGRect? = nil, size: CGSize, time: Double? = nil) {
        if look != self.look {
            self.look = look
            build(look)
        }
        let plan = Self.plan(look.stage)
        let (lo, hi) = Self.bounds(plan, focus: focus)
        if let time, framed, let last = lastFrameAt {
            let blend = Float(min(1, max(0, time - last) * 7))
            frameLo += (lo - frameLo) * blend
            frameHi += (hi - frameHi) * blend
            if simd_length(frameLo - lo) + simd_length(frameHi - hi) < 0.002 { frameLo = lo; frameHi = hi }
        } else {
            frameLo = lo
            frameHi = hi
        }
        framed = true
        lastFrameAt = time
        let area = area ?? Self.defaultArea(size)
        let key = "\(look.stage) \(yaw) \(size.width) \(size.height) \(area) \(frameLo) \(frameHi)"
        if key != viewKey {
            viewKey = key
            aim(yaw: yaw, size: size, area: area)
        }
    }

    /// Par défaut, la Maison occupe le haut de l'écran : le bas reçoit les lettres.
    static func defaultArea(_ size: CGSize) -> CGRect {
        CGRect(x: 0, y: size.height * 0.04, width: size.width, height: size.height * 0.72)
    }

    /// Ce qu'il faut voir : la Maison et sa plateforme, ou une pièce et un peu autour.
    static func bounds(_ plan: Plan, focus: Kind?) -> (SIMD3<Float>, SIMD3<Float>) {
        if let focus, let room = plan.rooms.first(where: { $0.kind == focus }) {
            // La boutique montre aussi sa devanture, sur le mur de gauche : la porte et la lanterne (`leftWall`).
            let left = focus == .boutique ? min(room.x - 0.1, -0.35) : room.x - 0.1
            return (SIMD3(left, room.y - 0.06, -depth), SIMD3(room.x + room.w + 0.1, room.y + room.h + 0.06, 0.12))
        }
        return (SIMD3(-0.5, waterY, -depth - 0.1), SIMD3(plan.width + 0.2, plan.roofTop, 0.3))
    }

    /// La pièce sous le doigt (sa coupe, vue de face), nil ailleurs.
    func room(at point: CGPoint, size: CGSize) -> Kind? {
        guard let look else { return nil }
        let project = projector(size: size)
        for room in Self.plan(look.stage).rooms {
            let corners = [SIMD3<Float>(room.x, room.y, 0), SIMD3(room.x + room.w, room.y, 0), SIMD3(room.x + room.w, room.y + room.h, 0),
                           SIMD3(room.x, room.y + room.h, 0), SIMD3(room.x, room.y + room.h, -Self.depth), SIMD3(room.x, room.y, -Self.depth)]
            let points = corners.compactMap(project)
            guard points.count == corners.count else { continue }
            let path = Path { $0.addLines(points); $0.closeSubpath() }
            if path.contains(point) { return room.kind }
        }
        return nil
    }

    // MARK: - Caméra

    private func aim(yaw: Double, size: CGSize, area: CGRect) {
        let elevation = Float(Self.elevation * .pi / 180), angle = Float((Self.baseYaw + yaw) * .pi / 180)
        let toCamera = SIMD3<Float>(sin(angle) * cos(elevation), sin(elevation), cos(angle) * cos(elevation))
        forward = -toCamera
        right = simd_normalize(simd_cross([0, 1, 0], toCamera))
        up = simd_cross(toCamera, right)
        // Ce qui doit tenir dans `area` : la Maison et sa plateforme, ou la pièce touchée.
        let lo = frameLo, hi = frameHi
        let center = (lo + hi) / 2
        var halfW: Float = 0, halfH: Float = 0
        for i in 0..<8 {
            let corner = SIMD3<Float>(i & 1 == 0 ? lo.x : hi.x, i & 2 == 0 ? lo.y : hi.y, i & 4 == 0 ? lo.z : hi.z) - center
            halfW = max(halfW, abs(simd_dot(corner, right)))
            halfH = max(halfH, abs(simd_dot(corner, up)))
        }
        // Demi-hauteur visible de l'écran entier, en unités du monde, pour que le cadre remplisse `area`.
        let height = Float(max(1, size.height))
        let span = max(halfW / 0.97 * height / Float(max(1, area.width)), halfH / 0.97 * height / Float(max(1, area.height)))
        let fov = Float(Self.fieldOfView * .pi / 180)
        distance = span / tan(fov / 2)
        // Le centre du cadre au centre de `area` (unités du monde par point, à la distance du cadre).
        let perPoint = 2 * span / height
        let target = center - right * Float(area.midX - size.width / 2) * perPoint + up * Float(area.midY - size.height / 2) * perPoint
        eye = target + toCamera * distance
        camera.camera.fieldOfViewInDegrees = Float(Self.fieldOfView)
        camera.look(at: target, from: eye, relativeTo: nil)
    }

    /// Monde → écran, avec la caméra de la scène (nil derrière la caméra).
    func projector(size: CGSize) -> (SIMD3<Float>) -> CGPoint? {
        let f = Float(size.height) / 2 / tan(Float(Self.fieldOfView * .pi / 360))
        let eye = eye, right = right, up = up, forward = forward
        let cx = Float(size.width) / 2, cy = Float(size.height) / 2
        return { p in
            let d = p - eye, z = simd_dot(d, forward)
            guard z > 0.01 else { return nil }
            return CGPoint(x: Double(cx + f * simd_dot(d, right) / z), y: Double(cy - f * simd_dot(d, up) / z))
        }
    }

    /// Le décor 2D autour de la scène : même caméra, lumières allumées, pieds des pilotis.
    func backdrop(size: CGSize, time: Double) -> HouseBackdropArt {
        let plan = Self.plan(look?.stage ?? 0)
        let f = Double(size.height) / 2 / tan(Self.fieldOfView * .pi / 360)
        // L'horizon : là où le regard est à l'horizontale.
        let horizon = Double(size.height) / 2 - f * Double(simd_dot(simd_normalize(SIMD3<Float>(forward.x, 0, forward.z)), up) / simd_dot(simd_normalize(SIMD3<Float>(forward.x, 0, forward.z)), forward))
        // Le lointain reste fixe dans le monde : où tombe, à l'écran, la direction du regard de départ (sans `yaw`).
        let base = Float(Self.baseYaw * .pi / 180), ahead = SIMD3<Float>(-sin(base), 0, -cos(base))
        let pan = f * Double(simd_dot(ahead, right) / max(0.05, simd_dot(ahead, forward)))
        // Sur l'eau, à `y` points sous l'horizon, un point est à hauteur × f / y de la caméra ; il ne glisse plus à la
        // distance de la Maison, et glisse dans l'autre sens devant elle.
        let reach = Double(distance) * cos(Self.elevation * .pi / 180), height = max(0.1, Double(eye.y - Self.waterY))
        return HouseBackdropArt(time: time, project: projector(size: size), horizon: horizon, pan: pan, nearFactor: reach / (f * height),
                                unit: f / Double(distance),
                                tilt: sin(Self.elevation * .pi / 180), waterY: Self.waterY, lights: lights, pilings: pilings,
                                footprint: [[-0.74, Self.waterY, 0.36], [plan.width + 0.24, Self.waterY, 0.36],
                                            [plan.width + 0.24, Self.waterY, -Self.depth - 0.18], [-0.74, Self.waterY, -Self.depth - 0.18]],
                                height: plan.top + Self.roofH, chimney: (look?.restored.contains(.door) ?? false) ? chimney : nil,
                                sailboats: (look?.stage ?? 0) >= 3)
    }

    // MARK: - Construction

    private func build(_ look: HouseLook) {
        house.removeFromParent()
        house = Entity()
        root.addChild(house)
        parent = house
        dim = 0
        lights = []
        pilings = []
        chimney = nil
        let plan = Self.plan(look.stage), facade = Self.facade(look.stage)
        deck(plan, facade, look)
        shell(plan, facade)
        for room in plan.rooms { self.room(room, plan, look) }
        roof(plan, facade, look)
        leftWall(plan, facade, look)
        dressing(plan, facade, look)
        if plan.tower { tower(plan, facade) }
    }

    // MARK: - Outils : volumes

    static let unitBox = MeshResource.generateBox(size: 1)
    static let unitCylinder = MeshResource.generateCylinder(height: 1, radius: 0.5)
    static let unitSphere = MeshResource.generateSphere(radius: 0.5)
    static let unitCone = MeshResource.generateCone(height: 1, radius: 0.5)
    /// Carré (0…1)² dans le plan xy, face vers +z ; l'image se lit à l'endroit (haut de l'image en y = 1).
    static let unitQuad: MeshResource = {
        var d = MeshDescriptor(name: "quad")
        d.positions = MeshBuffers.Positions([[0, 0, 0], [1, 0, 0], [1, 1, 0], [0, 1, 0]])
        d.normals = MeshBuffers.Normals([[0, 0, 1], [0, 0, 1], [0, 0, 1], [0, 0, 1]])
        d.textureCoordinates = MeshBuffers.TextureCoordinates([[0, 0], [1, 0], [1, 1], [0, 1]])
        d.primitives = .triangles([0, 1, 2, 0, 2, 3])
        return try! MeshResource.generate(from: [d])
    }()

    /// Boîte : coin bas, arrière, gauche en (x, y, z), puis largeur, hauteur, profondeur.
    @discardableResult
    func box(_ x: Float, _ y: Float, _ z: Float, _ w: Float, _ h: Float, _ d: Float, _ material: any RealityKit.Material, radius: Float = 0) -> ModelEntity {
        let entity: ModelEntity
        if radius > 0 {
            entity = ModelEntity(mesh: .generateBox(width: w, height: h, depth: d, cornerRadius: radius), materials: [material])
        } else {
            entity = ModelEntity(mesh: Self.unitBox, materials: [material])
            entity.scale = [w, h, d]
        }
        entity.position = [x + w / 2, y + h / 2, z + d / 2]
        parent.addChild(entity)
        return entity
    }

    /// Tige ronde entre deux points.
    @discardableResult
    func rod(_ from: SIMD3<Float>, _ to: SIMD3<Float>, r: Float, _ material: any RealityKit.Material) -> ModelEntity {
        let (a, b) = from.y <= to.y ? (from, to) : (to, from)
        let d = b - a, length = max(0.0001, simd_length(d))
        let entity = ModelEntity(mesh: Self.unitCylinder, materials: [material])
        entity.position = (a + b) / 2
        entity.scale = [r * 2, length, r * 2]
        entity.orientation = simd_quatf(from: [0, 1, 0], to: d / length)
        parent.addChild(entity)
        return entity
    }

    @discardableResult
    func ball(_ at: SIMD3<Float>, r: Float, _ material: any RealityKit.Material, squash: SIMD3<Float> = [1, 1, 1]) -> ModelEntity {
        let entity = ModelEntity(mesh: Self.unitSphere, materials: [material])
        entity.position = at
        entity.scale = squash * (r * 2)
        parent.addChild(entity)
        return entity
    }

    /// Cône posé en `base`, pointe en haut.
    @discardableResult
    func cone(_ base: SIMD3<Float>, r: Float, h: Float, _ material: any RealityKit.Material) -> ModelEntity {
        let entity = ModelEntity(mesh: Self.unitCone, materials: [material])
        entity.position = base + [0, h / 2, 0]
        entity.scale = [r * 2, h, r * 2]
        parent.addChild(entity)
        return entity
    }

    /// Panneau plat habillé d'une image : coin bas-gauche `o`, côté `u` (vers la droite de l'image), côté `v` (vers le haut).
    /// La face visible est celle de u × v.
    @discardableResult
    func panel(_ o: SIMD3<Float>, _ u: SIMD3<Float>, _ v: SIMD3<Float>, _ material: any RealityKit.Material) -> ModelEntity {
        let entity = ModelEntity(mesh: Self.unitQuad, materials: [material])
        let n = simd_normalize(simd_cross(u, v))
        entity.transform = Transform(matrix: float4x4(columns: (SIMD4(u, 0), SIMD4(v, 0), SIMD4(n, 0), SIMD4(o, 1))))
        parent.addChild(entity)
        return entity
    }

    /// Triangle vertical face à +z (le pignon), image répétée tous les `tile`.
    func triangle(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>, _ material: any RealityKit.Material, tile: SIMD2<Float>) {
        var d = MeshDescriptor(name: "pignon")
        d.positions = MeshBuffers.Positions([a, b, c])
        d.normals = MeshBuffers.Normals([[0, 0, 1], [0, 0, 1], [0, 0, 1]])
        d.textureCoordinates = MeshBuffers.TextureCoordinates([a, b, c].map { [$0.x / tile.x, $0.y / tile.y] })
        d.primitives = .triangles([0, 1, 2])
        guard let mesh = try? MeshResource.generate(from: [d]) else { return }
        parent.addChild(ModelEntity(mesh: mesh, materials: [material]))
    }

    /// Drap jeté sur un meuble qui dort : un voile qui épouse la boîte et retombe en plis jusqu'au sol.
    func drape(_ x: Float, _ y: Float, _ z: Float, _ w: Float, _ h: Float, _ d: Float) {
        let margin: Float = 0.1, nx = 26, nz = 20
        func height(_ px: Float, _ pz: Float) -> Float {
            let dx = max(0, max(x - px, px - (x + w))), dz = max(0, max(z - pz, pz - (z + d)))
            let t = min(1, hypot(dx, dz) / margin)
            // Le tissu tombe presque droit le long du meuble, puis s'évase au sol, en plis.
            let fall = pow(1 - t, 2.4)
            let folds = sin(px * 52 + pz * 37) * 0.06 * t * (1 - t) * 4
            return h * (fall * (1 + folds) - (t == 0 ? 0.035 * (1 + sin(px * 21) * sin(pz * 17)) : 0))
        }
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = [], uvs: [SIMD2<Float>] = [], indices: [UInt32] = []
        let e: Float = 0.004
        for j in 0...nz {
            for i in 0...nx {
                let px = x - margin + (w + 2 * margin) * Float(i) / Float(nx), pz = z - margin + (d + 2 * margin) * Float(j) / Float(nz)
                positions.append([px, y + 0.002 + height(px, pz), pz])
                normals.append(simd_normalize([height(px - e, pz) - height(px + e, pz), 2 * e, height(px, pz - e) - height(px, pz + e)]))
                uvs.append([Float(i) / Float(nx), Float(j) / Float(nz)])
            }
        }
        for j in 0..<nz {
            for i in 0..<nx {
                let a = UInt32(j * (nx + 1) + i), b = a + 1, c = a + UInt32(nx + 1), e = c + 1
                indices += [a, c, b, b, c, e]
            }
        }
        var descriptor = MeshDescriptor(name: "drap")
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.normals = MeshBuffers.Normals(normals)
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(uvs)
        descriptor.primitives = .triangles(indices)
        guard let mesh = try? MeshResource.generate(from: [descriptor]) else { return }
        // Le drap reste clair dans la pénombre : c'est lui qu'on remarque.
        var linen = PhysicallyBasedMaterial()
        linen.baseColor = .init(tint: UIColor(red: 0.56, green: 0.58, blue: 0.62, alpha: 1))
        linen.roughness = .init(scale: 0.95)
        linen.faceCulling = .none
        parent.addChild(ModelEntity(mesh: mesh, materials: [linen]))
    }

    // MARK: - Outils : matières

    /// Couleur CSS → couleur de matière ; assombrie et bleuie dans une pièce qui dort.
    func color(_ css: String) -> UIColor {
        var c = CSSColor(css)
        if dim > 0 { c = c.mix(CSSColor("#0b1420"), Double(dim) * 0.6) }
        return UIColor(red: c.r / 255, green: c.g / 255, blue: c.b / 255, alpha: 1)
    }

    func paint(_ css: String, rough: Float = 0.85, metal: Float = 0, glow: Float = 0, coat: Float = 0) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: color(css))
        material.roughness = .init(scale: rough)
        material.metallic = .init(scale: metal)
        if coat > 0 { material.clearcoat = .init(scale: coat) }
        if glow > 0 {
            material.emissiveColor = .init(color: color(css))
            material.emissiveIntensity = glow
        }
        return material
    }

    var gold: PhysicallyBasedMaterial { paint("#dcae54", rough: 0.25, metal: 1) }

    func pearl(_ css: String) -> PhysicallyBasedMaterial { paint(css, rough: 0.2, coat: 1) }

    func glass(_ css: String = "#cfeef2", opacity: Float = 0.22) -> PhysicallyBasedMaterial {
        var material = paint(css, rough: 0.05, coat: 1)
        material.blending = .transparent(opacity: .init(scale: opacity))
        return material
    }

    /// Matière habillée d'une image dessinée par code ; `glow` : l'image éclaire d'elle-même (pièce allumée, vitre).
    func skin(_ texture: TextureResource?, tint: String = "#ffffff", rough: Float = 0.85, glow: Float = 0, repeatX: Float = 1, repeatY: Float = 1,
              cutout: Bool = false) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: color(tint), texture: texture.map { .init($0) })
        material.roughness = .init(scale: rough)
        if glow > 0, let texture {
            material.emissiveColor = .init(color: color(tint), texture: .init(texture))
            material.emissiveIntensity = glow
        }
        if repeatX != 1 || repeatY != 1 { material.textureCoordinateTransform = .init(scale: [repeatX, repeatY]) }
        if cutout {
            material.blending = .transparent(opacity: 1.0)
            material.opacityThreshold = 0.02
            material.faceCulling = .none
        }
        return material
    }

    /// Une vraie lampe, et son halo dans le décor 2D.
    func light(_ at: SIMD3<Float>, _ css: String, intensity: Float, reach: Float, halo: Float, strength: Double = 1) {
        if intensity > 0 {
            let lamp = PointLight()
            lamp.light = PointLightComponent(color: UIColor(Color(hex: css)), intensity: intensity, attenuationRadius: reach)
            lamp.position = at
            parent.addChild(lamp)
        }
        lights.append(.init(at: parent.convert(position: at, to: nil), hex: css, radius: halo, strength: strength))
    }
}
