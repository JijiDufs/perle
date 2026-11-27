import PearlCore
import RealityKit
import SwiftUI

/// L'extérieur de la Maison : ponton et pilotis, murs et planchers, toit, enseigne, porte, lanterne, et ce qui
/// arrive avec les rangs (jardinières, guirlande, fanion, tour).
extension House3DScene {
    // MARK: - Ponton et pilotis

    func deck(_ p: Plan, _ f: Facade, _ look: HouseLook) {
        let D = Self.depth, water = Self.waterY
        let wood = f.worn ? "#9a8873" : "#b08e6e"
        let post = paint("#5a4a3c", rough: 0.95)
        let x0: Float = -0.74, x1 = p.width + 0.24, z0 = -D - 0.18, z1: Float = 0.36
        // La plateforme de la Maison.
        box(x0, -0.075, z0, x1 - x0, 0.07, z1 - z0, paint(shadeColor(wood, 0.45)))
        panel([x0, 0, z1], [x1 - x0, 0, 0], [0, 0, z0 - z1], skin(Self.planks(worn: f.worn), tint: wood, repeatX: (x1 - x0) / 1.3, repeatY: (z1 - z0) / 0.5))
        box(x0 - 0.01, -0.085, z1, x1 - x0 + 0.02, 0.09, 0.03, paint(shadeColor(wood, 0.3)))
        box(x0 - 0.03, -0.085, z0, 0.03, 0.09, z1 - z0 + 0.03, paint(shadeColor(wood, 0.3)))
        // Pilotis, et leurs croisillons côté façade.
        var front: [Float] = []
        var x = x0 + 0.1
        while x <= x1 - 0.05 {
            for z in [z0 + 0.1, z1 - 0.08] {
                rod([x, water - 0.06, z], [x, -0.07, z], r: 0.036, post)
                pilings.append([x, water, z])
            }
            front.append(x)
            x += (x1 - x0 - 0.2) / Float(max(3, Int((x1 - x0) / 0.62)))
        }
        for (a, b) in zip(front, front.dropFirst()) {
            rod([a, -0.1, z1 - 0.08], [b, water + 0.1, z1 - 0.08], r: 0.011, post)
            rod([b, -0.1, z1 - 0.08], [a, water + 0.1, z1 - 0.08], r: 0.011, post)
        }

        // Le ponton, qui vient vers nous : la Maison est au bout.
        let pier = Entity()
        pier.position = [-0.46, 0, z1]
        pier.orientation = simd_quatf(angle: -0.5, axis: [0, 1, 0])
        house.addChild(pier)
        parent = pier
        let length: Float = 5, half: Float = 0.25
        box(-half, -0.065, 0, half * 2, 0.06, length, paint(shadeColor(wood, 0.45)))
        panel([-half, 0, length], [half * 2, 0, 0], [0, 0, -length], skin(Self.planks(worn: f.worn), tint: wood, repeatX: 0.4, repeatY: length / 0.5))
        for side in [-half - 0.02, half] { box(side, -0.07, 0, 0.02, 0.085, length, paint(shadeColor(wood, 0.3))) }
        let rope = paint("#d9c9a0", rough: 1)
        var previous: SIMD3<Float>?
        var z: Float = 0.45
        while z < length {
            for side in [-half + 0.03, half - 0.03] {
                rod([side, water - 0.06, z], [side, -0.06, z], r: 0.03, post)
                pilings.append(pier.convert(position: [side, water, z], to: nil))
            }
            // Poteaux et cordage, côté large.
            let top = SIMD3<Float>(-half + 0.03, 0.2, z)
            rod([top.x, 0, z], top, r: 0.016, post)
            ball(top, r: 0.022, post)
            if let previous {
                let sag = (previous + top) / 2 - [0, 0.05, 0]
                rod(previous - [0, 0.02, 0], sag, r: 0.006, rope)
                rod(sag, top - [0, 0.02, 0], r: 0.006, rope)
            }
            previous = top
            z += 0.72
        }
        parent = house

        // Bitte d'amarrage, paniers d'huîtres, tonneau : la vie du ponton.
        rod([x0 + 0.1, 0, z1 - 0.1], [x0 + 0.1, 0.09, z1 - 0.1], r: 0.03, post)
        ball([x0 + 0.1, 0.035, z1 - 0.1], r: 0.05, rope, squash: [1, 0.35, 1])
        let wicker = paint("#8a6a44", rough: 1)
        for (bx, bz) in [(Float(0.2), Float(0.2)), (0.4, 0.24)] {
            rod([bx, 0, bz], [bx, 0.07, bz], r: 0.055, wicker)
            for k in 0..<4 {
                let a = Float(k) * 1.7
                ball([bx + cos(a) * 0.022, 0.075, bz + sin(a) * 0.022], r: 0.022, paint(k % 2 == 0 ? "#8f9690" : "#a9a69a", rough: 0.9), squash: [1.2, 0.5, 0.9])
            }
        }
        let bx = p.width - 0.12, bz: Float = 0.2
        rod([bx, 0, bz], [bx, 0.17, bz], r: 0.07, paint("#8a5f3c"))
        for y in [Float(0.035), 0.135] { rod([bx, y, bz], [bx, y + 0.012, bz], r: 0.073, paint("#4a4a4c", rough: 0.5, metal: 1)) }
        // L'échelle qui descend à l'eau, et la barque.
        let lx = p.width * 0.7
        for side in [lx - 0.06, lx + 0.06] { rod([side, water - 0.05, z1 + 0.04], [side, 0.1, z1 + 0.04], r: 0.01, post) }
        for k in 0..<5 { rod([lx - 0.06, -0.09 - Float(k) * 0.09, z1 + 0.04], [lx + 0.06, -0.09 - Float(k) * 0.09 + 0.0001, z1 + 0.04], r: 0.008, post) }
        boat(at: [p.width * 0.7 + 0.25, water, z1 + 0.42], f)
    }

    /// La barque de Rose, amarrée devant.
    private func boat(at position: SIMD3<Float>, _ f: Facade) {
        let node = Entity()
        node.position = position
        node.orientation = simd_quatf(angle: 0.35, axis: [0, 1, 0])
        house.addChild(node)
        parent = node
        let hull = paint(f.worn ? "#b9b2a4" : "#f4efe4", rough: 0.6), stripe = paint(f.worn ? "#7d6a5c" : f.door, rough: 0.6)
        let inside = paint("#b08e6e")
        box(-0.3, -0.01, -0.1, 0.52, 0.03, 0.2, hull)
        for (z, lean) in [(Float(-0.11), Float(-0.22)), (0.09, 0.22)] {
            let side = box(-0.3, 0.0, z, 0.52, 0.1, 0.02, hull)
            side.orientation = simd_quatf(angle: lean, axis: [1, 0, 0])
            let rail = box(-0.3, 0.085, z + lean * 0.1 - 0.004, 0.52, 0.02, 0.028, stripe)
            rail.orientation = simd_quatf(angle: lean, axis: [1, 0, 0])
        }
        box(-0.31, 0, -0.1, 0.02, 0.1, 0.2, hull)
        // La proue en pointe.
        for (z, turn) in [(Float(-0.1), Float(-0.42)), (0.08, 0.42)] {
            let bow = box(0.2, 0, z, 0.2, 0.1, 0.02, hull)
            bow.orientation = simd_quatf(angle: turn, axis: [0, 1, 0])
            bow.position.z += turn > 0 ? -0.04 : 0.04
        }
        for x in [Float(-0.16), 0.05] { box(x, 0.05, -0.1, 0.06, 0.012, 0.2, inside) }
        rod([-0.2, 0.09, 0.1], [0.24, 0.13, 0.16], r: 0.007, inside)
        pilings.append(node.convert(position: [0, 0, 0], to: nil))
        parent = house
    }

    // MARK: - Murs, planchers, coupe de la façade

    func shell(_ p: Plan, _ f: Facade) {
        let W = Self.wall, D = Self.depth, B = Self.body
        let core = paint(shadeColor(f.siding, 0.3))
        let cut = paint(f.cut, rough: 0.55)
        func siding(_ length: Float, _ height: Float) -> PhysicallyBasedMaterial {
            skin(Self.planks(worn: f.worn), tint: f.siding, repeatX: length / 1.5, repeatY: height / 0.52)
        }
        // Mur du fond et murs de côté.
        box(-W, 0, -D - W, B + 2 * W, p.top, W, core)
        box(-W, 0, -D, W, p.top, D, core)
        box(B, 0, -D, W, p.top, D, core)
        panel([-W - 0.002, 0, -D - W], [0, 0, D + W], [0, p.top, 0], siding(D + W, p.top))
        let wingTop = Self.groundH + Self.floorH
        let rightFrom: Float = p.wing ? wingTop : 0
        if p.top > rightFrom + 0.01 {
            panel([B + W + 0.002, rightFrom, 0], [0, 0, -D - W], [0, p.top - rightFrom, 0], siding(D + W, p.top - rightFrom))
        }
        // Planchers et plafond, cloison entre les deux pièces d'un étage.
        var levels: [Float] = [Self.groundH]
        if p.top > Self.groundH + 0.01 { levels.append(Self.groundH + Self.floorH) }
        if p.top > Self.groundH + Self.floorH + 0.01 { levels.append(p.top) }
        for y in levels { box(-W, y - W / 2, -D, B + 2 * W, W, D, core) }
        let partition = min(p.top, Self.groundH + Self.floorH)
        box(Self.split - W / 2, 0, -D, W, partition, D, core)
        // La coupe : là où la façade a été ôtée, un cadre peint comme celui d'une maison de poupée.
        let t: Float = 0.018
        for x in [-W, B] { box(x - 0.004, 0, 0, W + 0.008, p.top + W / 2, t, cut) }
        box(Self.split - W / 2 - 0.004, 0, 0, W + 0.008, partition, t, cut)
        for y in levels { box(-W, y - W / 2 - 0.004, 0, B + 2 * W, W + 0.008, t, cut) }
        box(-W - 0.004, -0.012, 0, B + 2 * W + 0.008, 0.024, t, cut)

        guard p.wing else { return }
        // L'aile du musée : un pavillon à toit-terrasse, balustrade dorée.
        let x1 = B + Self.wingW
        box(B + W, 0, -D - W, Self.wingW, wingTop, W, core)
        box(x1, 0, -D - W, W, wingTop, D + W, core)
        panel([x1 + W + 0.002, 0, 0], [0, 0, -D - W], [0, wingTop, 0], siding(D + W, wingTop))
        box(B + W - 0.02, wingTop, -D - W - 0.03, Self.wingW + W + 0.06, 0.06, D + W + 0.07, paint(f.trim == "#d8b25a" ? "#efe6d2" : f.trim))
        box(x1 - 0.004, 0, 0, W + 0.008, wingTop, t, cut)
        box(B + W, wingTop - 0.004, 0, Self.wingW + W, 0.068, t, cut)
        box(B + W, -0.012, 0, Self.wingW + W, 0.024, t, cut)
        let rail = wingTop + 0.19
        rod([B + W + 0.02, rail, 0.02], [x1 + W, rail, 0.02], r: 0.009, gold)
        rod([x1 + W, rail, 0.02], [x1 + W, rail + 0.0001, -D - W], r: 0.009, gold)
        var x = B + W + 0.04
        while x <= x1 + W {
            rod([x, wingTop + 0.06, 0.02], [x, rail, 0.02], r: 0.006, gold)
            x += 0.115
        }
        var z: Float = -0.1
        while z > -D - W {
            rod([x1 + W, wingTop + 0.06, z], [x1 + W, rail, z], r: 0.006, gold)
            z -= 0.115
        }
    }

    // MARK: - Toit, enseigne

    func roof(_ p: Plan, _ f: Facade, _ look: HouseLook) {
        let W = Self.wall, D = Self.depth, B = Self.body
        let ridge = SIMD3<Float>(B / 2, p.top + Self.roofH, 0)
        let overhang: Float = 0.13, run = B / 2 + W + overhang
        let rise = Self.roofH * run / (B / 2 + W)
        let length = hypot(run, rise), slope = atan2(rise, run)
        let zBack = -D - W - 0.09, zFront: Float = 0.1
        let under = paint(shadeColor(f.roof, 0.35))
        let tiles = skin(Self.shingles(worn: f.worn), tint: f.roof, rough: 0.8, repeatX: (zFront - zBack) / 0.72, repeatY: length / 0.56)
        let trim = paint(f.trim, rough: 0.55)
        for side in [Float(-1), 1] {
            let eave = SIMD3<Float>(ridge.x + side * run, ridge.y - rise, 0)
            let middle = (eave + ridge) / 2
            let normal = SIMD3<Float>(side * rise, run, 0) / length
            let slab = box(0, 0, zBack, length, 0.04, zFront - zBack, under)
            slab.position = [middle.x, middle.y, (zBack + zFront) / 2] + normal * 0.02
            slab.orientation = simd_quatf(angle: -side * slope, axis: [0, 0, 1])
            // Les tuiles, rangées vers le faîte.
            let lift = normal * 0.042
            if side < 0 {
                panel([eave.x, eave.y, zBack] + lift, [0, 0, zFront - zBack], ridge - eave, tiles)
            } else {
                panel([eave.x, eave.y, zFront] + lift, [0, 0, zBack - zFront], ridge - eave, tiles)
            }
            // Planche de rive, en façade.
            let rake = box(0, 0, zFront, length + 0.03, 0.065, 0.03, trim)
            rake.position = [middle.x, middle.y, zFront + 0.015] + normal * 0.012
            rake.orientation = simd_quatf(angle: -side * slope, axis: [0, 0, 1])
        }
        rod([ridge.x, ridge.y + 0.035, zBack], [ridge.x, ridge.y + 0.0351, zFront + 0.03], r: 0.022, trim)
        // Le pignon, en bardage : c'est lui qui porte l'enseigne.
        triangle([-W, p.top, 0.002], [B + W, p.top, 0.002], [ridge.x, ridge.y, 0.002],
                 skin(Self.planks(worn: f.worn), tint: f.siding), tile: [1.5, 0.52])
        // La cheminée.
        let cx: Float = B * 0.76, cz = -D * 0.62
        box(cx - 0.075, p.top + 0.1, cz - 0.075, 0.15, 0.56, 0.15, paint(f.worn ? "#7d6a60" : "#b0705a", rough: 0.95))
        box(cx - 0.09, p.top + 0.66, cz - 0.09, 0.18, 0.035, 0.18, paint("#5a5552", rough: 0.9))
        chimney = [cx, p.top + 0.72, cz]

        // L'enseigne : grise et de travers tant que sa lettre n'est pas lue ; Maison Rose, puis Pearl Inc.
        let restored = look.restored.contains(.sign)
        let pearlInc = restored && look.pearlInc
        let width: Float = pearlInc ? 1.02 : 0.86, height: Float = pearlInc ? 0.25 : 0.215
        let node = Entity()
        node.position = [ridge.x, p.top + 0.045 + height / 2, 0.012]
        if !restored { node.orientation = simd_quatf(angle: -0.09, axis: [0, 0, 1]) }
        house.addChild(node)
        parent = node
        box(-width / 2, -height / 2, 0, width, height, 0.014, paint(pearlInc ? "#16233a" : restored ? "#e9d6a8" : "#6f6c66"), radius: 0.006)
        panel([-width / 2, -height / 2, 0.016], [width, 0, 0], [0, height, 0],
              skin(Self.sign(pearlInc ? .pearlInc : restored ? .rose : .faded), rough: 0.6, glow: pearlInc ? 0.35 : 0, cutout: true))
        parent = house
    }

    // MARK: - Le mur de gauche : la porte, la lanterne, les fenêtres

    func leftWall(_ p: Plan, _ f: Facade, _ look: HouseLook) {
        let W = Self.wall, x = -W - 0.004
        let trim = paint(f.trim, rough: 0.55)
        // La porte donne sur le ponton : clouée de planches, puis repeinte, son carreau éclairé.
        let open = look.restored.contains(.door)
        let z0: Float = -0.5, z1: Float = -0.22, h: Float = 0.54
        panel([x - 0.004, 0, z0], [0, 0, z1 - z0], [0, h, 0], skin(Self.door(open: open, paint: f.door), rough: 0.6, glow: open ? 0.18 : 0))
        box(x - 0.02, 0, z0 - 0.03, 0.02, h + 0.03, 0.03, trim)
        box(x - 0.02, 0, z1, 0.02, h + 0.03, 0.03, trim)
        box(x - 0.026, h, z0 - 0.045, 0.026, 0.035, z1 - z0 + 0.09, trim)
        box(x - 0.1, 0, z0 - 0.03, 0.1, 0.018, z1 - z0 + 0.06, paint(shadeColor(f.trim, 0.25)))
        if open {
            ball([x - 0.014, 0.25, z1 - 0.04], r: 0.014, gold)
        } else {
            for (y, turn) in [(Float(0.33), Float(0.5)), (0.2, -0.42)] {
                let plank = box(x - 0.022, y, z0 - 0.05, 0.014, 0.05, z1 - z0 + 0.1, paint("#7a6450", rough: 1))
                plank.orientation = simd_quatf(angle: turn, axis: [1, 0, 0])
            }
        }

        // La lanterne, au-dessus de la porte : éteinte et de guingois, ou allumée.
        let lit = look.restored.contains(.lantern)
        let iron = paint("#2a2622", rough: 0.6)
        let zc = (z0 + z1) / 2, out: Float = x - 0.17
        rod([x, 0.695, zc], [out, 0.695, zc], r: 0.008, iron)
        rod([x, 0.62, zc], [out + 0.05, 0.695, zc], r: 0.005, iron)
        let node = Entity()
        node.position = [out, 0.685, zc]
        if !lit { node.orientation = simd_quatf(angle: 0.3, axis: [0, 0, 1]) }
        house.addChild(node)
        parent = node
        rod([0, -0.03, 0], [0, 0, 0], r: 0.004, iron)
        cone([0, -0.045, 0], r: 0.042, h: 0.03, iron)
        box(-0.027, -0.115, -0.027, 0.054, 0.07, 0.054, lit ? paint("#ffd27a", rough: 0.4, glow: 5) : paint("#5a6468", rough: 0.3))
        for (dx, dz) in [(Float(-0.029), Float(-0.029)), (0.029, -0.029), (-0.029, 0.029), (0.029, 0.029)] {
            rod([dx, -0.118, dz], [dx, -0.043, dz], r: 0.004, iron)
        }
        box(-0.034, -0.124, -0.034, 0.068, 0.01, 0.068, iron)
        if lit { light([0, -0.08, 0], "#ffc56e", intensity: 2600, reach: 1.5, halo: 0.34) }
        parent = house

        // Une fenêtre par étage, éclairée quand la pièce derrière vit ; volets et jardinière avec la boutique repeinte.
        var floors: [(y: Float, lit: Bool)] = []
        if look.stage >= 1 { floors.append((Self.groundH, Self.isLit(.bureau, look))) }
        if look.stage >= 3 { floors.append((Self.groundH + Self.floorH, true)) }
        for floor in floors {
            let wy = floor.y + 0.2, wz: Float = -0.47, ww: Float = 0.26, wh: Float = 0.3
            panel([x - 0.003, wy, wz], [0, 0, ww], [0, wh, 0], skin(Self.window(floor.lit ? .lit : .dark), rough: 0.3, glow: floor.lit ? 0.45 : 0))
            box(x - 0.02, wy - 0.02, wz - 0.02, 0.02, 0.02, ww + 0.04, trim)
            if floor.lit { light([x - 0.03, wy + wh / 2, wz + ww / 2], "#ffd08a", intensity: 0, reach: 0, halo: 0.22, strength: 0.6) }
            guard look.stage >= 2 else { continue }
            let shutter = paint(f.door, rough: 0.6)
            for z in [wz - 0.085, wz + ww + 0.005] { box(x - 0.012, wy, z, 0.012, wh, 0.08, shutter) }
            flowerBox(x: x - 0.07, y: wy - 0.075, z: wz, length: ww, along: [0, 0, 1])
        }
    }

    /// Jardinière fleurie, le long de `along`.
    func flowerBox(x: Float, y: Float, z: Float, length: Float, along: SIMD3<Float>) {
        let size: SIMD3<Float> = along.z > 0 ? [0.06, 0.05, length] : [length, 0.05, 0.06]
        box(x, y, z, size.x, size.y, size.z, paint("#6a4630"))
        let count = Int(length / 0.045)
        for k in 0..<count {
            let at = SIMD3<Float>(x, y + 0.06, z) + along * (Float(k) + 0.5) * (length / Float(count)) + (along.z > 0 ? [0.03, 0, 0] : [0, 0, 0.03])
            ball(at - [0, 0.012, 0], r: 0.026, paint("#3f8a52", rough: 1))
            ball(at + [0, 0.012 + 0.008 * sin(Float(k) * 2.3), 0], r: 0.017, paint(["#ff8fb0", "#ffd27a", "#ffffff", "#ff6f6f"][k % 4], rough: 0.7))
        }
    }

    // MARK: - Ce qui arrive avec les rangs

    func dressing(_ p: Plan, _ f: Facade, _ look: HouseLook) {
        let D = Self.depth, B = Self.body
        if look.stage >= 2 {
            // Jardinières sur le ponton, de part et d'autre de la coupe, et guirlande jusqu'au mât du ponton.
            flowerBox(x: 0.62, y: 0, z: 0.26, length: 0.34, along: [1, 0, 0])
            flowerBox(x: 1.2, y: 0, z: 0.26, length: 0.34, along: [1, 0, 0])
            let pole = SIMD3<Float>(-0.66, 0.78, 0.28)
            rod([pole.x, 0, pole.z], pole, r: 0.012, paint("#5a4a3c"))
            let from = SIMD3<Float>(-Self.wall - 0.12, p.top - 0.06, 0.1)
            var previous = from
            let wire = paint("#2a2622")
            for k in 1...9 {
                let t = Float(k) / 9
                var at = from + (pole - from) * t
                at.y -= 0.16 * sin(t * .pi)
                rod(previous, at, r: 0.003, wire)
                if k < 9 {
                    let hex = ["#ffd27a", "#ff9fb8", "#9fe6e0"][k % 3]
                    ball(at - [0, 0.014, 0], r: 0.013, paint(hex, rough: 0.3, glow: 5))
                    if k % 3 == 1 { light(at, hex, intensity: 0, reach: 0, halo: 0.1, strength: 0.5) }
                }
                previous = at
            }
        }
        if look.stage >= 3 && !p.tower {
            // Le fanion Pearl Inc. au faîte.
            let foot = SIMD3<Float>(B / 2, p.top + Self.roofH + 0.03, -D / 2)
            rod(foot, foot + [0, 0.42, 0], r: 0.008, gold)
            ball(foot + [0, 0.43, 0], r: 0.016, gold)
            let flag = box(foot.x, foot.y + 0.3, foot.z - 0.003, 0.2, 0.1, 0.006, paint("#27395a", rough: 0.7))
            flag.orientation = simd_quatf(angle: -0.12, axis: [0, 0, 1])
            box(foot.x, foot.y + 0.34, foot.z - 0.004, 0.18, 0.012, 0.008, gold).orientation = simd_quatf(angle: -0.12, axis: [0, 0, 1])
        }
    }

    /// La tour de la Maison de haute joaillerie : lanterneau éclairé, dôme doré et flèche.
    func tower(_ p: Plan, _ f: Facade) {
        let D = Self.depth, cx = Self.body / 2, cz = -D / 2
        let base = p.top + Self.roofH - 0.2, side: Float = 0.38, height: Float = 0.62
        box(cx - side / 2, base, cz - side / 2, side, height, side, skin(Self.planks(worn: false), tint: f.siding, repeatX: 0.3, repeatY: 1.2))
        box(cx - side / 2 - 0.03, base + height, cz - side / 2 - 0.03, side + 0.06, 0.04, side + 0.06, gold)
        let glassOn = skin(Self.window(.lit), rough: 0.3, glow: 0.5)
        panel([cx - 0.1, base + 0.3, cz + side / 2 + 0.003], [0.2, 0, 0], [0, 0.26, 0], glassOn)
        panel([cx - side / 2 - 0.003, base + 0.3, cz - 0.1], [0, 0, 0.2], [0, 0.26, 0], glassOn)
        light([cx, base + 0.43, cz + side / 2 + 0.02], "#ffd08a", intensity: 0, reach: 0, halo: 0.26, strength: 0.7)
        ball([cx, base + height + 0.04, cz], r: 0.215, gold, squash: [1, 0.95, 1])
        rod([cx, base + height + 0.2, cz], [cx, base + height + 0.5, cz], r: 0.009, gold)
        ball([cx, base + height + 0.5, cz], r: 0.024, pearl("#fff6e6"))
    }
}
