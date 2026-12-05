import PearlCore
import RealityKit
import SwiftUI

/// Les pièces de la Maison et leurs meubles. Repère d'une pièce : x de gauche à droite, y du sol au plafond,
/// z du mur du fond (0) vers nous (la coupe de la façade, à `depth`).
extension House3DScene {
    /// Papier peint (fond, filet, lambris), sol et lumière de chaque pièce.
    struct RoomStyle {
        var wall: String, accent: String, wainscot: String, floor: String, light: String
    }

    static func style(_ kind: Kind) -> RoomStyle {
        switch kind {
        case .boutique: RoomStyle(wall: "#983653", accent: "#f0cf94", wainscot: "#f3e8d4", floor: "#b98a5e", light: "#ffd9a0")
        case .atelier: RoomStyle(wall: "#527a62", accent: "#e3d2a2", wainscot: "#9a7650", floor: "#a67c54", light: "#fff1c4")
        case .bureau: RoomStyle(wall: "#2a4c84", accent: "#e8c98c", wainscot: "#6e4a32", floor: "#9a6e4a", light: "#ffcf8a")
        case .grenier: RoomStyle(wall: "#8a6a4c", accent: "#b89a70", wainscot: "#7a5c40", floor: "#8f6a48", light: "#ff9fd0")
        case .salon: RoomStyle(wall: "#182c54", accent: "#e3c070", wainscot: "#f5eede", floor: "#efe8da", light: "#fff0c8")
        case .musee: RoomStyle(wall: "#48285f", accent: "#e3c070", wainscot: "#3a2748", floor: "#b08a62", light: "#ffe7b0")
        }
    }

    func room(_ r: Room, _ p: Plan, _ look: HouseLook) {
        let W = Self.wall, D = Self.depth
        let x0 = r.kind == .musee ? Self.body + W : r.x + (r.x > 0 ? W / 2 : 0)
        let x1 = r.kind == .musee ? Self.body + Self.wingW : (r.x + r.w < Self.body - 0.01 ? r.x + r.w - W / 2 : r.x + r.w)
        let y0 = r.y + (r.y > 0 ? W / 2 : 0), y1 = r.y + r.h - (r.kind == .musee ? 0 : W / 2)
        let w = x1 - x0, h = y1 - y0
        let node = Entity()
        node.position = [x0, y0, -D]
        house.addChild(node)
        parent = node
        let lit = Self.isLit(r.kind, look), style = Self.style(r.kind)
        dim = lit ? 0 : 1

        // Murs et sol : le papier peint éclaire un peu de lui-même quand la pièce vit.
        let paper: PhysicallyBasedMaterial
        if r.kind == .grenier {
            paper = skin(Self.planks(worn: true), tint: style.wall, glow: lit ? 0.12 : 0, repeatX: w / 1.4, repeatY: h / 0.5)
        } else {
            paper = skin(Self.wallpaper(style), glow: lit ? 0.1 : 0, repeatX: (w / 0.34).rounded(), repeatY: 1)
        }
        panel([0, 0, 0.002], [w, 0, 0], [0, h, 0], paper)
        let sideRepeat = (D / 0.34).rounded()
        var side = paper
        if r.kind != .grenier { side.textureCoordinateTransform = .init(scale: [sideRepeat, 1]) }
        panel([0.002, 0, D], [0, 0, -D], [0, h, 0], side)
        panel([w - 0.002, 0, 0], [0, 0, D], [0, h, 0], side)
        let floor = r.kind == .salon
            ? skin(Self.marble(), rough: 0.25, glow: lit ? 0.05 : 0, repeatX: w / 0.36, repeatY: D / 0.36)
            : skin(Self.planks(worn: false), tint: style.floor, rough: 0.6, glow: lit ? 0.05 : 0, repeatX: w / 1.2, repeatY: D / 0.5)
        panel([0, 0.002, D], [w, 0, 0], [0, 0, -D], floor)

        switch r.kind {
        case .boutique: boutique(w, h, look)
        case .atelier: atelier(w, h, look)
        case .bureau: bureau(w, h, look)
        case .grenier: grenier(w, h, look)
        case .salon: salon(w, h)
        case .musee: musee(w, h)
        }

        if lit {
            switch r.kind {
            case .salon: chandelier(w / 2, h, D * 0.55, style.light)
            case .musee: ceilingLamp(w / 2, h, D * 0.5, shade: "#e3c070", style.light, drop: 0.2, intensity: 3400, reach: 1.7, halo: 0.75)
            case .grenier: light([w * 0.5, h * 0.55, D * 0.6], style.light, intensity: 2600, reach: 1.1, halo: 0.5, strength: 0.75)
            case .atelier: ceilingLamp(w / 2, h, D * 0.55, shade: "#2f6b4a", style.light)
            case .bureau: ceilingLamp(w * 0.42, h, D * 0.55, shade: "#e8d2a6", style.light)
            case .boutique: ceilingLamp(w / 2, h, D * 0.55, shade: "#f3e2c0", style.light)
            }
        } else {
            // Toile d'araignée dans l'angle tant que la pièce dort.
            dim = 0
            panel([0, h - 0.24, 0.006], [0.24, 0, 0], [0, 0.24, 0], skin(Self.cobweb(), cutout: true))
            panel([w, h - 0.2, 0.007], [-0.2, 0, 0], [0, 0.2, 0], skin(Self.cobweb(), cutout: true))
        }
        dim = 0
        parent = house
    }

    /// Suspension : fil, abat-jour, ampoule, et la lumière de la pièce.
    func ceilingLamp(_ x: Float, _ h: Float, _ z: Float, shade: String, _ lightHex: String, drop: Float = 0.1,
                     intensity: Float = 1600, reach: Float = 1.25, halo: Float = 0.62) {
        rod([x, h - drop, z], [x, h, z], r: 0.004, paint("#2a2622"))
        cone([x, h - drop - 0.05, z], r: 0.078, h: 0.056, paint(shade, rough: 0.5))
        ball([x, h - drop - 0.046, z], r: 0.024, paint("#fff3d0", glow: 7))
        light([x, h - drop - 0.07, z], lightHex, intensity: intensity, reach: reach, halo: halo)
    }

    /// Le lustre du salon Pearl Inc. : couronne dorée et ses bougies.
    func chandelier(_ x: Float, _ h: Float, _ z: Float, _ lightHex: String) {
        let y = h - 0.17
        rod([x, y + 0.03, z], [x, h, z], r: 0.005, gold)
        ball([x, y + 0.02, z], r: 0.03, gold)
        for k in 0..<8 {
            let a = Float(k) / 8 * 2 * .pi, b = Float(k + 1) / 8 * 2 * .pi
            let at = SIMD3<Float>(x + cos(a) * 0.13, y, z + sin(a) * 0.075), next = SIMD3<Float>(x + cos(b) * 0.13, y, z + sin(b) * 0.075)
            rod(at, next + [0, 0.0001, 0], r: 0.006, gold)
            rod([x, y + 0.02, z], at, r: 0.003, gold)
            ball(at + [0, 0.022, 0], r: 0.013, paint("#fff3d0", glow: 8))
            ball(at - [0, 0.02, 0], r: 0.009, glass("#ffffff", opacity: 0.6))
        }
        light([x, y - 0.03, z], lightHex, intensity: 3400, reach: 1.8, halo: 0.95)
    }

    // MARK: - La boutique

    func boutique(_ w: Float, _ h: Float, _ look: HouseLook) {
        let open = look.restored.contains(.door)
        let wood = paint("#7a5236"), dark = paint("#4f3022")
        // Étagères au fond : des bocaux de perles quand la boutique revit.
        for (i, y) in [Float(0.37), 0.5].enumerated() {
            box(w - 0.55, y, 0.004, 0.5, 0.016, 0.1, wood)
            guard open else { continue }
            for k in 0..<4 {
                let x = w - 0.49 + Float(k) * 0.125
                let hex = ["#f3f0ea", "#e2b04a", "#f2b6c6", "#9fd6d2"][(k + i) % 4]
                rod([x, y + 0.016, 0.055], [x, y + 0.08, 0.055], r: 0.028, paint(tintColor(hex, 0.35), rough: 0.25, coat: 1))
                rod([x, y + 0.08, 0.055], [x, y + 0.092, 0.055], r: 0.022, gold)
            }
        }
        if !open { rod([w - 0.3, 0.41, 0.05], [w - 0.24, 0.4101, 0.06], r: 0.022, paint("#8a8a80")) }
        // Un tableau sur la cloison.
        panel([w - 0.006, 0.34, 0.2], [0, 0, 0.2], [0, 0.25, 0], skin(Self.painting(.pearl)))
        // Comptoir au fond à droite, dessus de marbre, caisse en laiton.
        let cx = w - 0.5
        box(cx, 0, 0.06, 0.42, 0.27, 0.17, wood)
        box(cx + 0.02, 0.03, 0.232, 0.38, 0.2, 0.004, dark)
        box(cx - 0.015, 0.27, 0.05, 0.45, 0.022, 0.2, paint("#efe8dc", rough: 0.3))
        if open {
            box(cx + 0.26, 0.292, 0.09, 0.11, 0.06, 0.09, gold, radius: 0.008)
            box(cx + 0.28, 0.352, 0.1, 0.07, 0.035, 0.05, gold, radius: 0.006)
            ball([cx + 0.315, 0.395, 0.125], r: 0.012, gold)
            // Un petit écrin ouvert et un plateau de perles sur le comptoir.
            box(cx + 0.05, 0.292, 0.11, 0.1, 0.012, 0.07, paint("#22324a"))
            for k in 0..<4 { ball([cx + 0.07 + Float(k) * 0.022, 0.31, 0.145], r: 0.009, pearl(["#f3f0ea", "#f2b6c6", "#e2b04a", "#f3f0ea"][k])) }
        }
        // Tapis.
        panel([0.14, 0.004, 0.63], [0.7, 0, 0], [0, 0, -0.34], skin(Self.rug(open ? "#a8324c" : "#6a5850")))
        // La vitrine, au milieu : la plus belle pièce sous verre ; sous un drap tant qu'elle dort.
        let vx: Float = 0.26, vz: Float = 0.38
        guard look.restored.contains(.vitrine) else {
            drape(vx, 0, vz, 0.42, 0.4, 0.2)
            return
        }
        box(vx, 0, vz, 0.42, 0.17, 0.2, dark, radius: 0.006)
        box(vx - 0.01, 0.17, vz - 0.01, 0.44, 0.014, 0.22, gold)
        box(vx + 0.13, 0.184, vz + 0.05, 0.16, 0.03, 0.1, paint("#1e2f4a", rough: 1), radius: 0.012)
        if let hex = look.showcaseHex {
            ball([vx + 0.21, 0.25, vz + 0.1], r: 0.042, pearl(hex))
            if let metal = look.showcaseMetalHex {
                ball([vx + 0.21, 0.222, vz + 0.1], r: 0.058, paint(metal, rough: 0.3, metal: 1), squash: [1, 0.22, 1])
            }
            light([vx + 0.21, 0.26, vz + 0.1], hex, intensity: 0, reach: 0, halo: 0.16, strength: 0.55)
        }
        box(vx + 0.01, 0.184, vz + 0.01, 0.4, 0.21, 0.18, glass())
        for (dx, dz) in [(Float(0.01), Float(0.01)), (0.41, 0.01), (0.01, 0.19), (0.41, 0.19)] {
            rod([vx + dx, 0.184, vz + dz], [vx + dx, 0.394, vz + dz], r: 0.004, gold)
        }
        box(vx + 0.005, 0.394, vz + 0.005, 0.41, 0.008, 0.19, gold)
    }

    // MARK: - L'atelier de Rose

    func atelier(_ w: Float, _ h: Float, _ look: HouseLook) {
        let ok = look.restored.contains(.workbench)
        // Panneau à outils au mur du fond.
        panel([w - 0.006, 0.36, 0.06], [0, 0, 0.54], [0, 0.24, 0], skin(Self.toolboard(tools: ok)))
        // L'établi : étau, lampe, perles en attente ; sous un drap tant qu'il dort.
        let bx = w - 0.74, bz: Float = 0.05
        if ok {
            let wood = paint("#8a5c3a"), top = paint("#b58a5e", rough: 0.6)
            for (dx, dz) in [(Float(0), Float(0)), (0.64, 0), (0, 0.2), (0.64, 0.2)] { box(bx + dx, 0, bz + dz, 0.035, 0.29, 0.035, wood) }
            box(bx - 0.015, 0.29, bz - 0.01, 0.705, 0.03, 0.26, top)
            box(bx + 0.02, 0.09, bz + 0.01, 0.635, 0.014, 0.21, wood)
            box(bx + 0.36, 0.15, bz + 0.02, 0.28, 0.14, 0.2, wood)
            for k in 0..<2 { ball([bx + 0.5, 0.185 + Float(k) * 0.065, bz + 0.225], r: 0.01, gold) }
            // Étau.
            let steel = paint("#6a747c", rough: 0.4, metal: 1)
            box(bx + 0.06, 0.32, bz + 0.07, 0.09, 0.05, 0.08, steel, radius: 0.006)
            rod([bx + 0.02, 0.345, bz + 0.11], [bx + 0.19, 0.3451, bz + 0.11], r: 0.006, steel)
            // Lampe d'établi.
            let green = paint("#2f6b4a", rough: 0.4)
            rod([bx + 0.6, 0.32, bz + 0.06], [bx + 0.57, 0.44, bz + 0.07], r: 0.006, green)
            rod([bx + 0.57, 0.44, bz + 0.07], [bx + 0.5, 0.47, bz + 0.1], r: 0.006, green)
            cone([bx + 0.5, 0.435, bz + 0.1], r: 0.045, h: 0.04, green)
            ball([bx + 0.5, 0.435, bz + 0.1], r: 0.016, paint("#fff3d0", glow: 7))
            light([bx + 0.5, 0.4, bz + 0.12], "#fff1c4", intensity: 0, reach: 0, halo: 0.2, strength: 0.7)
            // Un rang de perles en attente, un fil d'or.
            for k in 0..<6 { ball([bx + 0.22 + Float(k) * 0.03, 0.333, bz + 0.14], r: 0.012, pearl(k == 3 ? "#e2b04a" : "#f3f0ea")) }
            box(bx + 0.26, 0.321, bz + 0.05, 0.1, 0.008, 0.05, paint("#22324a"))
        } else {
            drape(bx, 0, bz, 0.68, 0.34, 0.24)
        }
        // Tabouret, caisse.
        let wood = paint("#7a5236")
        let sx = w - 0.4
        rod([sx, 0.15, 0.44], [sx, 0.17, 0.44], r: 0.055, wood)
        for k in 0..<3 {
            let a = Float(k) * 2.1
            rod([sx + cos(a) * 0.045, 0, 0.44 + sin(a) * 0.045], [sx + cos(a) * 0.03, 0.15, 0.44 + sin(a) * 0.03], r: 0.008, wood)
        }
        box(0.07, 0, 0.44, 0.15, 0.12, 0.13, skin(Self.planks(worn: true), tint: "#a8845c", repeatX: 0.2, repeatY: 0.5))
    }

    // MARK: - Le bureau de Rose

    func bureau(_ w: Float, _ h: Float, _ look: HouseLook) {
        let D = Self.depth, ok = look.restored.contains(.notebook)
        // Fenêtre au fond : volets clos, ou ouverte sur le soir, avec ses rideaux.
        panel([0.46, 0.22, 0.006], [0.3, 0, 0], [0, 0.34, 0], skin(Self.window(ok ? .dusk : .shut), rough: 0.3, glow: ok ? 0.35 : 0))
        if ok {
            for x in [Float(0.415), 0.745] { box(x, 0.2, 0.01, 0.06, 0.38, 0.012, paint("#e9d3b0", rough: 1), radius: 0.005) }
            rod([0.4, 0.585, 0.02], [0.82, 0.5851, 0.02], r: 0.006, gold)
        }
        // Le portrait de Rose, sur la cloison.
        panel([w - 0.006, 0.26, 0.24], [0, 0, 0.22], [0, 0.28, 0], skin(Self.portrait(clean: ok)))
        // Bibliothèque.
        box(w - 0.21, 0, 0.01, 0.2, 0.52, 0.15, paint("#553626"))
        panel([w - 0.195, 0.02, 0.162], [0.17, 0, 0], [0, 0.48, 0], skin(Self.books()))
        // Le bureau, sa chaise ; le carnet ouvert et la bougie quand la lettre est lue.
        let wood = paint("#6a4430"), dx: Float = 0.33, dz: Float = 0.1
        box(dx, 0.235, dz, 0.48, 0.025, 0.22, paint("#7a5038", rough: 0.5))
        box(dx + 0.01, 0, dz + 0.01, 0.13, 0.235, 0.2, wood)
        box(dx + 0.44, 0, dz + 0.01, 0.03, 0.235, 0.2, wood)
        ball([dx + 0.075, 0.17, dz + 0.215], r: 0.01, gold)
        ball([dx + 0.075, 0.08, dz + 0.215], r: 0.01, gold)
        if ok {
            panel([dx + 0.16, 0.2625, dz + 0.17], [0.2, 0, 0], [0, 0, -0.12], skin(Self.notebook()))
            rod([dx + 0.42, 0.26, dz + 0.07], [dx + 0.42, 0.32, dz + 0.07], r: 0.011, paint("#f4efe0"))
            ball([dx + 0.42, 0.335, dz + 0.07], r: 0.011, paint("#ffb347", glow: 9), squash: [0.8, 1.5, 0.8])
            light([dx + 0.42, 0.335, dz + 0.07], "#ffb347", intensity: 0, reach: 0, halo: 0.17, strength: 0.75)
            rod([dx + 0.1, 0.26, dz + 0.06], [dx + 0.1, 0.285, dz + 0.06], r: 0.014, paint("#1c2b44", rough: 0.3))
        } else {
            box(dx + 0.18, 0.26, dz + 0.07, 0.13, 0.018, 0.09, paint("#6a5648"))
        }
        box(dx + 0.2, 0.13, dz + 0.3, 0.11, 0.014, 0.1, wood)
        box(dx + 0.2, 0.144, dz + 0.39, 0.11, 0.16, 0.012, wood)
        for (cx, cz) in [(Float(0.2), Float(0.3)), (0.3, 0.3), (0.2, 0.39), (0.3, 0.39)] { box(dx + cx, 0, dz + cz, 0.012, 0.13, 0.012, wood) }
        // Le chat de la Maison, revenu quand la boutique a repris des couleurs.
        if ok && look.stage >= 2 {
            let fur = paint("#26262e", rough: 1), cx: Float = 0.3, cz = D - 0.13
            ball([cx, 0.05, cz], r: 0.05, fur, squash: [1.5, 1, 1])
            ball([cx - 0.04, 0.07, cz], r: 0.042, fur)
            ball([cx - 0.075, 0.125, cz + 0.005], r: 0.032, fur)
            for dz in [Float(-0.016), 0.022] { cone([cx - 0.078, 0.145, cz + dz], r: 0.012, h: 0.028, fur) }
            for dz in [Float(-0.005), 0.02] { ball([cx - 0.103, 0.13, cz + dz], r: 0.005, paint("#ffd84a", glow: 4)) }
            rod([cx + 0.06, 0.03, cz], [cx + 0.13, 0.04, cz + 0.03], r: 0.008, fur)
            rod([cx + 0.13, 0.04, cz + 0.03], [cx + 0.15, 0.1, cz + 0.03], r: 0.008, fur)
        }
    }

    // MARK: - Le grenier

    func grenier(_ w: Float, _ h: Float, _ look: HouseLook) {
        let ok = look.restored.contains(.box)
        // Œil-de-bœuf, filets de pêche, flotteurs de verre.
        panel([w - 0.6, 0.32, 0.006], [0.22, 0, 0], [0, 0.22, 0], skin(Self.window(ok ? .roundDusk : .roundDark), rough: 0.3, glow: ok ? 0.3 : 0, cutout: true))
        panel([w - 0.008, 0.14, 0.12], [0, 0, 0.4], [0, 0.42, 0], skin(Self.net(), cutout: true))
        // Malles et caisses.
        let trunk = paint("#7a5236"), band = paint("#c9a25a", rough: 0.4, metal: 1)
        let tx = w - 0.34
        box(tx, 0, 0.05, 0.28, 0.17, 0.19, trunk, radius: 0.012)
        for x in [tx + 0.04, tx + 0.22] { box(x, 0, 0.045, 0.018, 0.175, 0.2, band) }
        box(tx + 0.04, 0.17, 0.08, 0.17, 0.1, 0.13, skin(Self.planks(worn: true), tint: "#b08e66", repeatX: 0.2, repeatY: 0.5))
        box(0.06, 0, 0.36, 0.2, 0.14, 0.17, skin(Self.planks(worn: true), tint: "#9a7650", repeatX: 0.2, repeatY: 0.5))
        ball([w - 0.1, 0.045, 0.4], r: 0.045, paint("#3f9a8a", rough: 0.1, coat: 1))
        ball([w - 0.18, 0.035, 0.47], r: 0.035, paint("#4a7fb0", rough: 0.1, coat: 1))
        // La boîte : elle n'aurait pas dû briller.
        let bx: Float = 0.36, bz: Float = 0.4
        guard ok else {
            drape(bx, 0, bz, 0.17, 0.13, 0.13)
            return
        }
        box(bx, 0, bz, 0.17, 0.1, 0.13, paint("#3a0f2a", rough: 0.4), radius: 0.008)
        box(bx - 0.004, 0.1, bz - 0.004, 0.178, 0.008, 0.138, paint("#ff2f72", glow: 9))
        box(bx - 0.005, 0.108, bz - 0.005, 0.18, 0.03, 0.14, paint("#5a1840", rough: 0.4), radius: 0.008)
        ball([bx + 0.085, 0.07, bz + 0.133], r: 0.011, gold)
        light([bx + 0.085, 0.11, bz + 0.07], "#ff2f72", intensity: 900, reach: 0.55, halo: 0.3, strength: 0.9)
    }

    // MARK: - Le salon Pearl Inc.

    func salon(_ w: Float, _ h: Float) {
        // Grandes fenêtres, monogramme doré, présentoirs sous verre, banquette.
        for x in [w * 0.2, w * 0.8] {
            panel([x - 0.16, 0.12, 0.006], [0.32, 0, 0], [0, 0.42, 0], skin(Self.window(.dusk), rough: 0.3, glow: 0.35))
        }
        panel([w / 2 - 0.12, 0.2, 0.006], [0.24, 0, 0], [0, 0.24, 0], skin(Self.monogram(), rough: 0.3, glow: 0.4, cutout: true))
        panel([0.2, 0.004, 0.62], [w - 0.4, 0, 0], [0, 0, -0.4], skin(Self.rug("#22324a")))
        for (i, x) in [w * 0.22, w * 0.5, w * 0.78].enumerated() {
            let hex = ["#5d86ff", "#ff4060", "#4dffb0"][i]
            box(x - 0.1, 0, 0.26, 0.2, 0.22, 0.16, paint("#f3ecdc", rough: 0.5), radius: 0.006)
            box(x - 0.105, 0.22, 0.255, 0.21, 0.01, 0.17, gold)
            let gem = box(x - 0.028, 0.262, 0.312, 0.056, 0.056, 0.056, paint(hex, rough: 0.05, glow: 1.6, coat: 1))
            gem.orientation = simd_quatf(angle: .pi / 4, axis: simd_normalize([1, 0, 1]))
            box(x - 0.085, 0.23, 0.27, 0.17, 0.15, 0.13, glass(opacity: 0.16))
            light([x, 0.3, 0.34], hex, intensity: 0, reach: 0, halo: 0.12, strength: 0.6)
        }
        box(w * 0.34, 0, 0.5, 0.26, 0.09, 0.1, paint("#7a2a44", rough: 1), radius: 0.02)
        box(w * 0.34 + 0.4, 0, 0.5, 0.26, 0.09, 0.1, paint("#7a2a44", rough: 1), radius: 0.02)
    }

    // MARK: - L'aile du musée

    func musee(_ w: Float, _ h: Float) {
        let D = Self.depth
        // Tableaux, socles et cloches de verre, cordon rouge.
        panel([w - 0.44, 0.6, 0.006], [0.34, 0, 0], [0, 0.42, 0], skin(Self.painting(.lagoon), glow: 0.15))
        panel([w - 0.006, 0.66, 0.18], [0, 0, 0.3], [0, 0.37, 0], skin(Self.painting(.pearl), glow: 0.15))
        for (i, x) in [w * 0.2, w * 0.5, w * 0.8].enumerated() {
            let hex = ["#f3f0ea", "#e2b04a", "#33374a"][i]
            box(x - 0.07, 0, 0.24, 0.14, 0.32, 0.12, paint("#efe8da", rough: 0.5), radius: 0.005)
            box(x - 0.075, 0.32, 0.235, 0.15, 0.01, 0.13, gold)
            ball([x, 0.365, 0.3], r: 0.03, pearl(hex))
            ball([x, 0.37, 0.3], r: 0.058, glass(opacity: 0.18), squash: [1, 1.25, 1])
        }
        let rope = paint("#a0283a", rough: 1)
        let posts: [Float] = [0.06, w / 2, w - 0.06]
        for x in posts {
            rod([x, 0, D - 0.12], [x, 0.17, D - 0.12], r: 0.009, gold)
            ball([x, 0.18, D - 0.12], r: 0.016, gold)
            rod([x, 0, D - 0.12], [x, 0.012, D - 0.12], r: 0.03, gold)
        }
        for (a, b) in zip(posts, posts.dropFirst()) {
            let middle = SIMD3<Float>((a + b) / 2, 0.11, D - 0.12)
            rod([a, 0.16, D - 0.12], middle, r: 0.007, rope)
            rod(middle, [b, 0.16, D - 0.12], r: 0.007, rope)
        }
    }
}
