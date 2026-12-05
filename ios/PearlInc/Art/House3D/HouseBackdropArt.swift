import SwiftUI

/// Le décor de la Maison, dessiné par code autour de la scène 3D (`House3DScene`) et avec sa caméra : le ciel de fin
/// de journée, le lagon turquoise jusqu'à l'horizon, le reflet de la Maison et de ses lampes dans l'eau, les rides au
/// pied des pilotis ; par-dessus la scène, le halo des lampes et la fumée de la cheminée. Aucune règle de jeu ici.
struct HouseBackdropArt {
    /// Une lumière de la Maison : son halo, et son reflet dans l'eau.
    struct Light {
        var at: SIMD3<Float>
        var hex: String
        /// Rayon du halo, en unités du monde.
        var radius: Float
        var strength: Double
    }

    var time: Double
    /// Monde → écran (nil derrière la caméra).
    var project: (SIMD3<Float>) -> CGPoint?
    /// Hauteur de l'horizon à l'écran, points par unité du monde près de la Maison, aplatissement des cercles posés sur l'eau.
    var horizon: Double
    /// Quand la Maison tourne, le lointain (ciel, îlots, soleil) glisse de `pan` points : il reste fixe dans le monde.
    /// L'eau glisse de moins en moins en approchant de la Maison, puis dans l'autre sens devant elle (`nearFactor`).
    var pan: Double = 0
    var nearFactor: Double = 0
    var unit: Double
    var tilt: Double
    var waterY: Float
    var lights: [Light]
    /// Pieds des pilotis (et la barque), au niveau de l'eau.
    var pilings: [SIMD3<Float>]
    /// Contour de la plateforme, au niveau de l'eau, et hauteur de la Maison (pour son reflet).
    var footprint: [SIMD3<Float>]
    var height: Float
    /// Haut de la cheminée, quand elle fume.
    var chimney: SIMD3<Float>?
    /// Des voiliers au mouillage : la Maison attire du monde.
    var sailboats: Bool

    private static let tau = Double.pi * 2

    private static func seeded(_ seed: Int64) -> () -> Double {
        var s = seed
        return {
            s = (s * 16807) % 2_147_483_647
            return Double(s) / 2_147_483_647
        }
    }

    private func tone(_ hex: String, _ alpha: Double = 1) -> Color { Color(hex: hex).opacity(alpha) }

    /// Glissement d'un point de l'eau à la hauteur `y` de l'écran (le lointain à l'horizon `hz`, rien au pied de la Maison).
    private func shift(_ y: Double, _ hz: Double) -> Double { pan * (1 - max(0, y - hz) * nearFactor) }

    /// `x` ramené dans 0..<period (le ciel tourne en boucle, sur trois largeurs d'écran).
    private static func wrap(_ x: Double, _ period: Double) -> Double { (x.truncatingRemainder(dividingBy: period) + period).truncatingRemainder(dividingBy: period) }

    // MARK: - Sous la scène

    func draw(_ c: inout GraphicsContext, size: CGSize) {
        let w = Double(size.width), h = Double(size.height)
        let hz = min(h * 0.7, max(h * 0.05, horizon))
        drawSky(&c, w, hz)
        drawSea(&c, w, h, hz)
        drawReflections(&c, w, h, hz)
        drawRings(&c)
    }

    private func drawSky(_ c: inout GraphicsContext, _ w: Double, _ hz: Double) {
        c.fill(Path(CGRect(x: 0, y: 0, width: w, height: hz + 1)), with: .linearGradient(
            Gradient(stops: [.init(color: tone("#1b2552"), location: 0), .init(color: tone("#4a4b8c"), location: 0.38),
                             .init(color: tone("#c87a98"), location: 0.72), .init(color: tone("#ffb884"), location: 0.93),
                             .init(color: tone("#ffd9a0"), location: 1)]),
            startPoint: .zero, endPoint: CGPoint(x: 0, y: hz)))
        let rand = Self.seeded(17)
        // Premières étoiles, en haut.
        let sky = w * 3
        for _ in 0..<138 {
            let x = Self.wrap(rand() * sky + pan, sky) - w, y = rand() * hz * 0.6, r = 0.5 + rand() * 1.1, phase = rand() * Self.tau
            let twinkle = 0.35 + 0.35 * sin(time * 1.6 + phase)
            c.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(tone("#fff6e0", twinkle * (1 - y / (hz * 0.62)))))
        }
        // Le soleil qui se couche, à droite, derrière la Maison.
        let sx = w * 0.8 + pan
        var glow = c
        glow.blendMode = .plusLighter
        glow.fill(Path(CGRect(x: 0, y: 0, width: w, height: hz)), with: .radialGradient(
            Gradient(colors: [tone("#fff0b0", 0.75), tone("#ffb060", 0.28), tone("#ff9060", 0)]),
            center: CGPoint(x: sx, y: hz), startRadius: 0, endRadius: w * 0.62))
        c.fill(Path(ellipseIn: CGRect(x: sx - w * 0.045, y: hz - w * 0.045, width: w * 0.09, height: w * 0.09)), with: .color(tone("#fff6d8")))
        // Nuages étirés, roses par-dessous.
        for _ in 0..<21 {
            let x = Self.wrap(rand() * sky + pan, sky) - w, y = hz * (0.3 + rand() * 0.55), cw = w * (0.18 + rand() * 0.3), ch = hz * (0.018 + rand() * 0.03)
            var cloud = c
            cloud.addFilter(.blur(radius: ch * 0.7))
            cloud.fill(Path(ellipseIn: CGRect(x: x - cw / 2, y: y - ch, width: cw, height: ch * 2)), with: .color(tone("#ff9fa8", 0.42)))
            cloud.fill(Path(ellipseIn: CGRect(x: x - cw * 0.4, y: y - ch * 1.5, width: cw * 0.8, height: ch * 1.4)), with: .color(tone("#6a5a9a", 0.4)))
        }
        // Îlots au loin, phare, voiliers.
        // D'autres îlots hors champ, qu'on découvre en tournant la Maison.
        for (x0, x1, height) in [(-1.7, -1.35, 0.025), (-1.1, -0.68, 0.036), (-0.05, 0.36, 0.05), (0.52, 0.7, 0.028),
                                 (1.12, 1.55, 0.044), (1.85, 2.15, 0.03)] {
            var islet = Path()
            islet.move(to: CGPoint(x: w * x0 + pan, y: hz + 1))
            islet.addQuadCurve(to: CGPoint(x: w * x1 + pan, y: hz + 1), control: CGPoint(x: w * (x0 * 0.6 + x1 * 0.4) + pan, y: hz - hz * height * 2.4))
            islet.closeSubpath()
            c.fill(islet, with: .color(tone("#5a4a78")))
        }
        let lx = w * 0.13 + pan
        c.fill(Path(CGRect(x: lx - 2, y: hz - hz * 0.13, width: 4, height: hz * 0.09)), with: .color(tone("#3a2f58")))
        let beam = 0.5 + 0.5 * sin(time * 1.2)
        glow.fill(Path(ellipseIn: CGRect(x: lx - 9, y: hz - hz * 0.13 - 9, width: 18, height: 18)), with: .radialGradient(
            Gradient(colors: [tone("#fff0b0", 0.9 * beam), tone("#fff0b0", 0)]), center: CGPoint(x: lx, y: hz - hz * 0.13), startRadius: 0, endRadius: 9))
        guard sailboats else { return }
        for (fx, s) in [(0.42, 1.0), (0.6, 0.7)] {
            let bx = w * fx + pan, by = hz + 2
            var hull = Path()
            hull.move(to: CGPoint(x: bx - 9 * s, y: by - 3 * s))
            hull.addLine(to: CGPoint(x: bx + 9 * s, y: by - 3 * s))
            hull.addLine(to: CGPoint(x: bx + 6 * s, y: by))
            hull.addLine(to: CGPoint(x: bx - 6 * s, y: by))
            hull.closeSubpath()
            c.fill(hull, with: .color(tone("#3a2f58")))
            var sail = Path()
            sail.move(to: CGPoint(x: bx, y: by - 19 * s))
            sail.addLine(to: CGPoint(x: bx, y: by - 4 * s))
            sail.addLine(to: CGPoint(x: bx + 8 * s, y: by - 4 * s))
            sail.closeSubpath()
            c.fill(sail, with: .color(tone("#fff0e0", 0.85)))
        }
    }

    private func drawSea(_ c: inout GraphicsContext, _ w: Double, _ h: Double, _ hz: Double) {
        // Le lagon : le ciel s'y reflète à l'horizon, puis le turquoise, plus profond vers nous.
        c.fill(Path(CGRect(x: 0, y: hz, width: w, height: h - hz)), with: .linearGradient(
            Gradient(stops: [.init(color: tone("#ffc79a"), location: 0), .init(color: tone("#e9a7a0"), location: 0.035),
                             .init(color: tone("#7fc9c2"), location: 0.13), .init(color: tone("#2fa7ad"), location: 0.3),
                             .init(color: tone("#157c8c"), location: 0.58), .init(color: tone("#0c5468"), location: 1)]),
            startPoint: CGPoint(x: 0, y: hz), endPoint: CGPoint(x: 0, y: h)))
        var light = c
        light.blendMode = .plusLighter
        // Le chemin du soleil sur l'eau.
        let sx = w * 0.8 + pan, rand = Self.seeded(29)
        for i in 0..<70 {
            let k = Double(i) / 70, y = hz + 2 + (h - hz) * 0.55 * k * k
            let spread = w * (0.03 + 0.16 * k), x = sx + (rand() - 0.5) * 2 * spread
            let length = (6 + rand() * 22) * (0.5 + k), flicker = 0.5 + 0.5 * sin(time * 2.2 + Double(i) * 1.7)
            light.fill(Path(roundedRect: CGRect(x: x - length / 2, y: y, width: length, height: 1.2 + k * 1.6), cornerRadius: 1),
                       with: .color(tone("#ffe2a8", (0.5 - 0.4 * k) * flicker)))
        }
        // Les rides du lagon : plus serrées vers l'horizon, elles glissent lentement.
        for i in 0..<120 {
            let k = 0.03 + rand() * 0.97, y = hz + (h - hz) * k * k
            let length = (10 + rand() * 40) * (0.35 + k)
            let drift = Self.wrap(rand() * w + time * (4 + 10 * k) + shift(y, hz), w + 80) - 40
            let pulse = 0.5 + 0.5 * sin(time * 0.9 + Double(i))
            var ripple = Path()
            ripple.move(to: CGPoint(x: drift - length / 2, y: y))
            ripple.addQuadCurve(to: CGPoint(x: drift + length / 2, y: y), control: CGPoint(x: drift, y: y - 1.5 - 2.5 * k))
            light.stroke(ripple, with: .color(tone("#d8fff4", (0.07 + 0.11 * k) * pulse)), lineWidth: 0.8 + k)
        }
    }

    /// Le reflet de la Maison (sombre) et de ses lampes (chaud), brouillé par l'eau.
    private func drawReflections(_ c: inout GraphicsContext, _ w: Double, _ h: Double, _ hz: Double) {
        let foot = footprint.compactMap(project)
        let mirrored = footprint.compactMap { project([$0.x, 2 * waterY - height, $0.z]) }
        if foot.count == footprint.count, mirrored.count == footprint.count {
            var hull = Path()
            hull.addLines([foot[3], foot[2], foot[1], mirrored[1], mirrored[0], foot[0]])
            hull.closeSubpath()
            let top = foot.map { Double($0.y) }.min() ?? hz, bottom = mirrored.map { Double($0.y) }.max() ?? h
            var shade = c
            shade.addFilter(.blur(radius: unit * 0.22))
            shade.fill(hull, with: .linearGradient(Gradient(colors: [tone("#06303c", 0.42), tone("#06303c", 0.18), tone("#06303c", 0)]),
                                                   startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: bottom)))
        }
        var glow = c
        glow.blendMode = .plusLighter
        // Seules les vraies lampes se reflètent (pas les bougies ni la guirlande).
        for (i, lamp) in lights.enumerated() where lamp.radius >= 0.3 {
            guard let p = project([lamp.at.x, 2 * waterY - lamp.at.y, lamp.at.z]) else { continue }
            let rx = Double(lamp.radius) * unit * 0.5, ry = rx * 1.3
            var streak = glow
            streak.translateBy(x: p.x, y: p.y)
            streak.scaleBy(x: 1, y: ry / rx)
            streak.fill(Path(ellipseIn: CGRect(x: -rx, y: -rx, width: rx * 2, height: rx * 2)), with: .radialGradient(
                Gradient(colors: [tone(lamp.hex, 0.1 * lamp.strength), tone(lamp.hex, 0)]), center: .zero, startRadius: 0, endRadius: rx))
            // Éclats brisés par les rides.
            let rand = Self.seeded(Int64(41 + i * 7))
            for k in 0..<9 {
                let t = rand() - 0.5
                let y = p.y + t * ry * 1.7 + sin(time * 1.3 + Double(k + i)) * 2
                let length = rx * (0.25 + rand() * 0.9) * (1 - abs(t) * 1.2)
                let x = p.x + (rand() - 0.5) * rx * 0.9 + sin(time + Double(k)) * 3
                glow.fill(Path(roundedRect: CGRect(x: x - length / 2, y: y, width: length, height: 1.4), cornerRadius: 1),
                          with: .color(tone(lamp.hex, (0.12 + rand() * 0.2) * lamp.strength)))
            }
        }
    }

    /// Rides en anneaux au pied de chaque pilotis.
    private func drawRings(_ c: inout GraphicsContext) {
        for (i, foot) in pilings.enumerated() {
            guard let p = project(foot) else { continue }
            for ring in 0..<2 {
                let phase = (time * 0.35 + Double(i) * 0.37 + Double(ring) * 0.5).truncatingRemainder(dividingBy: 1)
                let rx = unit * (0.05 + 0.1 * phase), ry = rx * max(0.18, tilt * 1.25)
                c.stroke(Path(ellipseIn: CGRect(x: p.x - rx, y: p.y - ry, width: rx * 2, height: ry * 2)),
                         with: .color(tone("#e8fff8", 0.42 * (1 - phase))), lineWidth: 1.2)
            }
        }
    }

    // MARK: - Par-dessus la scène

    func drawOverlay(_ c: inout GraphicsContext, size: CGSize) {
        var glow = c
        glow.blendMode = .plusLighter
        for (i, lamp) in lights.enumerated() {
            guard let p = project(lamp.at) else { continue }
            let r = Double(lamp.radius) * unit
            let breath = 0.92 + 0.08 * sin(time * 1.4 + Double(i) * 1.9)
            glow.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)), with: .radialGradient(
                Gradient(colors: [tone(lamp.hex, 0.17 * lamp.strength * breath), tone(lamp.hex, 0.06 * lamp.strength * breath), tone(lamp.hex, 0)]),
                center: p, startRadius: 0, endRadius: r))
        }
        // La fumée de la cheminée : quelqu'un vit de nouveau ici.
        if let chimney, let p = project(chimney) {
            for k in 0..<7 {
                let age = (time * 0.12 + Double(k) / 7).truncatingRemainder(dividingBy: 1)
                let x = p.x + sin(age * 5 + Double(k)) * unit * 0.05 + age * unit * 0.22, y = p.y - age * unit * 0.75
                let r = unit * (0.035 + 0.1 * age)
                var puff = c
                puff.addFilter(.blur(radius: r * 0.5))
                puff.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(tone("#e8dce8", 0.3 * (1 - age))))
            }
        }
        // Vignette douce, comme au lagon.
        let w = Double(size.width), h = Double(size.height)
        c.fill(Path(CGRect(origin: .zero, size: size)), with: .radialGradient(
            Gradient(colors: [tone("#061420", 0), tone("#061420", 0.42)]),
            center: CGPoint(x: w / 2, y: h * 0.48), startRadius: min(w, h) * 0.45, endRadius: max(w, h) * 0.78))
    }
}
