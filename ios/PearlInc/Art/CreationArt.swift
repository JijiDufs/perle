import SwiftUI

/// Les créations de l'atelier. Chaque recette a sa photo (`CreationPhotos/creation-<recette>.png`, bijoux inventés par
/// Kling dans le style des écrins, choix de Jules) ; sans photo, on retombe sur le dessin par code : une monture
/// dessinée et par-dessus les vraies perles utilisées, avec leur photo (`PearlArt`).
/// Tout tient dans le carré (−1…1)², y vers le bas : à l'appelant de placer et d'agrandir. Aucune règle de jeu.
enum CreationArt {
    struct Look {
        var recipeId: String
        /// Type du bijou (bague, boucles, bracelet, broche, collier, pendentif) : sert si la recette est inconnue.
        var type: String
        /// Couleur du métal de la monture.
        var metal: String
        /// Les perles serties, dans l'ordre des emplacements.
        var pearls: [PearlLook]
        var cracked: [Bool] = []

        /// Ce qui change le dessin (pour ne refaire une image que si la création change).
        var key: String {
            ([recipeId, type, metal] + pearls.enumerated().map { i, p in
                "\(p.id).\(p.shape ?? "").\(p.overtone ?? "").\(p.mark ?? "").\(p.seed).\(i < cracked.count && cracked[i])"
            }).joined(separator: "|")
        }
    }

    /// Emplacement d'une perle sur la monture.
    struct Slot {
        var x: Double, y: Double, r: Double
    }

    private enum Design { case ring, haloRing, earrings, bracelet, brooch, strand, drops, sun }

    private static func design(_ look: Look) -> Design {
        switch look.recipeId {
        case "premiere-lueur": .ring
        case "nuit-encre": .haloRing
        case "jumelles": .earrings
        case "maree-basse": .bracelet
        case "baroque": .brooch
        case "rivage": .strand
        case "aube-rosee": .drops
        case "soleil": .sun
        default:
            switch look.type {
            case "boucles": .earrings
            case "bracelet": .bracelet
            case "broche": .brooch
            case "collier": .strand
            case "pendentif": .sun
            default: .ring
            }
        }
    }

    // Proportions des montures (dans le carré −1…1).
    private static let ringCenterY = 0.3, strandCenterY = -0.06, strandRadius = 0.74, braceletRadius = 0.7
    private static let dropsCenterY = -0.24, dropsRadius = 0.7

    /// Où se pose chaque perle (l'établi range les perles en miroir de ces emplacements).
    static func slots(_ look: Look) -> [Slot] {
        let n = max(1, look.pearls.count), mid = Double(n - 1) / 2
        switch design(look) {
        case .ring: return [Slot(x: 0, y: -0.17, r: 0.36)]
        case .haloRing: return [Slot(x: 0, y: -0.17, r: 0.3)]
        case .sun: return [Slot(x: 0, y: 0.3, r: 0.29)]
        case .earrings: return (0..<n).map { Slot(x: (Double($0) - mid) * 0.86, y: 0.5, r: 0.31) }
        case .brooch: return [Slot(x: -0.2, y: 0.14, r: 0.3), Slot(x: 0.32, y: -0.22, r: 0.23)].prefix(n).map { $0 }
        case .bracelet: return onArc((0..<n).map { _ in 0.19 }, radius: braceletRadius, cy: 0, gap: 0.1)
        case .strand:
            // Perles en chute : la plus grosse au milieu.
            return onArc((0..<n).map { 0.2 - 0.022 * abs(Double($0) - mid) }, radius: strandRadius, cy: strandCenterY, gap: 0.035)
        case .drops:
            return (0..<n).map { i in
                let off = Double(i) - mid, a = Double.pi / 2 - off * 0.46, r = 0.17 - 0.022 * abs(off)
                let hang = 0.1 + 0.07 * (mid - abs(off))
                return Slot(x: cos(a) * dropsRadius, y: dropsCenterY + sin(a) * dropsRadius + hang + r, r: r)
            }
        }
    }

    /// Des perles de rayons donnés, côte à côte sur le bas d'un cercle (de gauche à droite).
    private static func onArc(_ radii: [Double], radius: Double, cy: Double, gap: Double) -> [Slot] {
        var angles: [Double] = [], at = 0.0
        for (i, r) in radii.enumerated() {
            if i > 0 { at += (radii[i - 1] + r + gap) / radius }
            angles.append(at)
        }
        let middle = at / 2
        // Angle du canvas : π/2 en bas ; la première perle à gauche (angle plus grand).
        return zip(radii, angles).map { r, a in
            let angle = Double.pi / 2 + (middle - a)
            return Slot(x: cos(angle) * radius, y: cy + sin(angle) * radius, r: r)
        }
    }

    /// Photo de la recette, si elle est dans le bundle : `creation-<recette>-<perle>` quand la recette a une photo par
    /// sorte de perle (« Première lueur » accepte n'importe laquelle), sinon `creation-<recette>`.
    /// `-CreationDrawn` force le dessin par code.
    nonisolated(unsafe) private static var photos: [String: Image?] = [:]  // lu et écrit seulement en dessinant (fil principal)
    static func photo(_ look: Look) -> Image? {
        guard !ProcessInfo.processInfo.arguments.contains("-CreationDrawn") else { return nil }
        let base = "creation-" + look.recipeId
        return look.pearls.first.flatMap { load(base + "-" + $0.id) } ?? load(base)
    }
    private static func load(_ name: String) -> Image? {
        if photos[name] == nil {
            photos[name] = Bundle.main.url(forResource: name, withExtension: "png")
                .flatMap { UIImage(contentsOfFile: $0.path) }.map { Image(uiImage: $0) }
        }
        return photos[name] ?? nil
    }

    /// Dessine la création. `pearls: false` : avant le sertissage, sur l'établi (la photo du bijou, estompée comme un
    /// modèle à suivre ; en dessin par code, la monture seule, emplacements vides).
    static func draw(_ c: Canvas2D, _ look: Look, pearls: Bool = true, modelAlpha: Double = 0.3) {
        let m = look.metal, slots = Self.slots(look)
        c.save()
        defer { c.restore() }
        if let image = photo(look) {
            if !pearls { c.globalAlpha = modelAlpha }
            c.drawImage(image, -1, -1, 2, 2)
            return
        }
        func set(_ i: Int, cup: Bool = true) {
            let s = slots[i]
            if cup { bezel(c, m, s, empty: !pearls) }
            guard pearls, i < look.pearls.count else { return }
            c.drawOnScreen(s.x, s.y) { g, at, scale in
                PearlArt.draw(&g, at.x, at.y, s.r * scale, look.pearls[i], cracked: i < look.cracked.count && look.cracked[i], shadow: false)
            }
        }
        switch design(look) {
        case .ring, .haloRing:
            let s = slots[0], halo = design(look) == .haloRing
            band(c, m)
            // Le chaton : un col sous la perle, puis (bague cocktail) un entourage de petits diamants.
            tube(c, m, 0.1) { c.beginPath(); c.moveTo(-0.13, 0.02); c.lineTo(0.13, 0.02) }
            if halo {
                disc(c, m, s.x, s.y, s.r * 1.5)
                for k in 0..<16 {
                    let a = Double(k) / 16 * .pi * 2
                    JewelArt.drawGem(c, s.x + cos(a) * s.r * 1.28, s.y + sin(a) * s.r * 1.28, s.r * 0.17, "#dff1ff")
                }
            }
            set(0)
            for k in 0..<4 {
                let a = Double.pi / 4 + Double(k) * .pi / 2
                bead(c, m, s.x + cos(a) * s.r * 0.97, s.y + sin(a) * s.r * 0.97, s.r * (halo ? 0.13 : 0.16))
            }
        case .earrings:
            for (i, s) in slots.enumerated() {
                // Crochet d'oreille : monte, passe par-dessus, redescend derrière.
                let d = s.x < 0 ? -1.0 : 1.0, top = s.y - s.r - 0.1
                tube(c, m, 0.05) {
                    c.beginPath()
                    c.moveTo(s.x, top)
                    c.lineTo(s.x, -0.5)
                    c.bezierCurveTo(s.x, -1, s.x + d * 0.28, -1, s.x + d * 0.28, -0.5)
                    c.lineTo(s.x + d * 0.28, -0.3)
                }
                set(i, cup: false)
                cap(c, m, s)
                bead(c, m, s.x, top, 0.055)
            }
        case .bracelet:
            let R = braceletRadius
            chain(c, m, 0.075) { c.beginPath(); c.arc(0, 0, R, 0, .pi * 2) }
            clasp(c, m, 0, -R)
            spacers(c, m, slots, cx: 0, cy: 0, radius: R, r: 0.05)
            for i in slots.indices { set(i, cup: false) }
        case .brooch:
            // Un rameau : la tige, ses feuilles, et les perles en fruits.
            let p0 = (-0.84, 0.66), p1 = (-0.3, 0.56), p2 = (0.2, -0.1), p3 = (0.8, -0.7)
            func stem(_ t: Double) -> (Double, Double, Double) {
                let u = 1 - t
                let x = u * u * u * p0.0 + 3 * u * u * t * p1.0 + 3 * u * t * t * p2.0 + t * t * t * p3.0
                let y = u * u * u * p0.1 + 3 * u * u * t * p1.1 + 3 * u * t * t * p2.1 + t * t * t * p3.1
                let dx = 3 * u * u * (p1.0 - p0.0) + 6 * u * t * (p2.0 - p1.0) + 3 * t * t * (p3.0 - p2.0)
                let dy = 3 * u * u * (p1.1 - p0.1) + 6 * u * t * (p2.1 - p1.1) + 3 * t * t * (p3.1 - p2.1)
                return (x, y, atan2(dy, dx))
            }
            for (t, side, length) in [(0.1, -1.0, 0.4), (0.24, 1.0, 0.44), (0.42, -1.0, 0.42), (0.62, 1.0, 0.4), (0.74, -1.0, 0.36), (0.88, 1.0, 0.3)] {
                let (x, y, a) = stem(t)
                leaf(c, m, x, y, length, a + side * 0.9)
            }
            let tip = stem(1)
            leaf(c, m, tip.0 - 0.04, tip.1 + 0.04, 0.3, tip.2)
            tube(c, m, 0.06) { c.beginPath(); c.moveTo(p0.0, p0.1); c.bezierCurveTo(p1.0, p1.1, p2.0, p2.1, p3.0, p3.1) }
            for i in slots.indices {
                let s = slots[i]
                bezel(c, m, Slot(x: s.x, y: s.y, r: s.r * 0.72), empty: !pearls)
                set(i, cup: false)
                for k in 0..<3 {
                    let a = -Double.pi / 2 + Double(k) * .pi * 2 / 3 + 0.5
                    bead(c, m, s.x + cos(a) * s.r * 0.86, s.y + sin(a) * s.r * 0.86, s.r * 0.12)
                }
            }
        case .strand:
            let R = strandRadius, cy = strandCenterY
            let first = atan2(slots[0].y - cy, slots[0].x), last = atan2(slots[slots.count - 1].y - cy, slots[slots.count - 1].x)
            // Le fil du rang, puis la chaîne qui fait le tour par le haut, d'un bout du rang à l'autre.
            tube(c, m, 0.022) { c.beginPath(); c.arc(0, cy, R, last, first) }
            chain(c, m, 0.055) { c.beginPath(); c.arc(0, cy, R, first, last + .pi * 2) }
            clasp(c, m, 0, cy - R)
            spacers(c, m, slots, cx: 0, cy: cy, radius: R, r: 0.04)
            for i in slots.indices { set(i, cup: false) }
        case .drops:
            let R = dropsRadius, cy = dropsCenterY
            chain(c, m, 0.055) { c.beginPath(); c.arc(0, cy, R, 0, .pi * 2) }
            clasp(c, m, 0, cy - R)
            for (i, s) in slots.enumerated() {
                // Chaque perle pend à la chaîne par une tige.
                let a = atan2(s.y - cy, s.x), ax = cos(a) * R, ay = cy + sin(a) * R
                let hook = (s.x, s.y - s.r * 0.95)
                tube(c, m, 0.032) { c.beginPath(); c.moveTo(ax, ay); c.lineTo(hook.0, hook.1) }
                bead(c, m, ax, ay, 0.05)
                set(i, cup: false)
                cap(c, m, s)
            }
        case .sun:
            let s = slots[0]
            chain(c, m, 0.05) { c.beginPath(); c.moveTo(-0.64, -1); c.lineTo(0, -0.5); c.lineTo(0.64, -1) }
            // Les rayons, un long, un court.
            let count = 16
            for k in 0..<count {
                let a = Double(k) / Double(count) * .pi * 2 - .pi / 2, half = Double.pi / Double(count) * 0.72
                let outer = s.r * (k % 2 == 0 ? 2.15 : 1.7), inner = s.r * 1.1
                c.beginPath()
                c.moveTo(s.x + cos(a - half) * inner, s.y + sin(a - half) * inner)
                c.lineTo(s.x + cos(a) * outer, s.y + sin(a) * outer)
                c.lineTo(s.x + cos(a + half) * inner, s.y + sin(a + half) * inner)
                c.closePath()
                c.fillStyle = JewelArt.metalGradient(c, s.x + cos(a - 1.2) * outer, s.y + sin(a - 1.2) * outer, s.x + cos(a + 1.2) * outer, s.y + sin(a + 1.2) * outer, m)
                c.fill()
                outline(c, m, 0.014)
            }
            // La bélière.
            tube(c, m, 0.055) { c.beginPath(); c.ellipse(0, s.y - s.r * 2.15 - 0.07, 0.06, 0.11, 0, 0, .pi * 2) }
            disc(c, m, s.x, s.y, s.r * 1.24)
            set(0)
        }
    }

    // MARK: - Métal

    /// Liseré : sombre dessous, clair dessus, comme le bord poli des photos.
    private static func outline(_ c: Canvas2D, _ m: String, _ w: Double) {
        c.lineJoin = "round"
        c.strokeStyle = shadeColor(m, 0.5)
        c.lineWidth = w
        c.stroke()
    }

    /// Un fil de métal rond le long d'un chemin : bord sombre, corps en dégradé, filet de lumière.
    private static func tube(_ c: Canvas2D, _ m: String, _ w: Double, _ build: () -> Void) {
        c.save()
        c.lineCap = "round"
        c.lineJoin = "round"
        build()
        c.strokeStyle = shadeColor(m, 0.52)
        c.lineWidth = w
        c.stroke()
        c.strokeStyle = JewelArt.metalGradient(c, -1, -1, 1, 1, m)
        c.lineWidth = w * 0.74
        c.stroke()
        c.translate(-w * 0.1, -w * 0.13)
        build()
        c.strokeStyle = "rgba(255,255,255,0.72)"
        c.lineWidth = w * 0.17
        c.stroke()
        c.restore()
    }

    /// Une chaîne fine : des grains de métal le long d'un fil.
    private static func chain(_ c: Canvas2D, _ m: String, _ w: Double, _ build: () -> Void) {
        c.save()
        c.lineCap = "round"
        c.lineJoin = "round"
        build()
        c.strokeStyle = shadeColor(m, 0.4)
        c.lineWidth = w * 0.42
        c.stroke()
        c.setLineDash([w * 0.02, w * 1.25])
        c.strokeStyle = shadeColor(m, 0.5)
        c.lineWidth = w
        c.stroke()
        c.strokeStyle = JewelArt.metalGradient(c, -1, -1, 1, 1, m)
        c.lineWidth = w * 0.76
        c.stroke()
        c.translate(-w * 0.12, -w * 0.14)
        build()
        c.strokeStyle = "rgba(255,255,255,0.8)"
        c.lineWidth = w * 0.24
        c.stroke()
        c.restore()
    }

    /// Une bille de métal (grain, griffe).
    private static func bead(_ c: Canvas2D, _ m: String, _ x: Double, _ y: Double, _ r: Double) {
        c.beginPath()
        c.arc(x, y, r * 1.12, 0, .pi * 2)
        c.fillStyle = shadeColor(m, 0.52)
        c.fill()
        let g = c.createRadialGradient(x - r * 0.35, y - r * 0.4, r * 0.05, x, y, r)
        g.addColorStop(0, "#ffffff")
        g.addColorStop(0.3, tintColor(m, 0.45))
        g.addColorStop(0.7, m)
        g.addColorStop(1, shadeColor(m, 0.4))
        c.fillStyle = g
        c.beginPath()
        c.arc(x, y, r, 0, .pi * 2)
        c.fill()
    }

    /// Une plaque ronde de métal poli (fond d'un chaton, d'un entourage).
    private static func disc(_ c: Canvas2D, _ m: String, _ x: Double, _ y: Double, _ r: Double) {
        c.beginPath()
        c.arc(x, y, r, 0, .pi * 2)
        c.fillStyle = JewelArt.metalGradient(c, x - r, y - r, x + r, y + r, m)
        c.fill()
        outline(c, m, r * 0.05)
        c.beginPath()
        c.arc(x, y, r * 0.93, 0, .pi * 2)
        c.strokeStyle = "rgba(255,255,255,0.55)"
        c.lineWidth = r * 0.03
        c.stroke()
    }

    /// La sertissure d'une perle : un cercle de métal ; vide, on voit le fond du chaton.
    private static func bezel(_ c: Canvas2D, _ m: String, _ s: Slot, empty: Bool) {
        disc(c, m, s.x, s.y, s.r * 1.08)
        guard empty else { return }
        let g = c.createRadialGradient(s.x, s.y + s.r * 0.25, s.r * 0.1, s.x, s.y, s.r * 0.92)
        g.addColorStop(0, shadeColor(m, 0.35))
        g.addColorStop(1, shadeColor(m, 0.7))
        c.fillStyle = g
        c.beginPath()
        c.arc(s.x, s.y, s.r * 0.92, 0, .pi * 2)
        c.fill()
    }

    /// La calotte qui coiffe une perle pendue.
    private static func cap(_ c: Canvas2D, _ m: String, _ s: Slot) {
        let cut = s.y - s.r * 0.7, r = s.r * 0.4
        c.save()
        c.beginPath()
        c.rect(s.x - r * 1.2, cut - r * 1.3, r * 2.4, r * 1.3)
        c.clip()
        disc(c, m, s.x, cut, r)
        c.restore()
        tube(c, m, s.r * 0.1) { c.beginPath(); c.moveTo(s.x - r, cut); c.quadraticCurveTo(s.x, cut + r * 0.45, s.x + r, cut) }
    }

    /// Le fermoir : une boule entre deux anneaux.
    private static func clasp(_ c: Canvas2D, _ m: String, _ x: Double, _ y: Double) {
        for d in [-1.0, 1.0] {
            tube(c, m, 0.03) { c.beginPath(); c.arc(x + d * 0.14, y, 0.045, 0, .pi * 2) }
        }
        bead(c, m, x, y, 0.085)
    }

    /// Les petits grains de métal entre les perles d'un rang.
    private static func spacers(_ c: Canvas2D, _ m: String, _ slots: [Slot], cx: Double, cy: Double, radius: Double, r: Double) {
        guard let first = slots.first, let last = slots.last else { return }
        var angles: [Double] = []
        for (a, b) in zip(slots, slots.dropFirst()) {
            let ta = atan2(a.y - cy, a.x - cx), tb = atan2(b.y - cy, b.x - cx)
            // Au point de contact, pas au milieu des centres (les perles n'ont pas la même taille).
            angles.append(ta + (tb - ta) * a.r / (a.r + b.r))
        }
        angles.append(atan2(first.y - cy, first.x - cx) + (first.r + r * 1.2) / radius)
        angles.append(atan2(last.y - cy, last.x - cx) - (last.r + r * 1.2) / radius)
        for a in angles { bead(c, m, cx + cos(a) * radius, cy + sin(a) * radius, r) }
    }

    /// Une feuille en amande, avec sa nervure.
    private static func leaf(_ c: Canvas2D, _ m: String, _ x: Double, _ y: Double, _ length: Double, _ angle: Double) {
        c.save()
        c.translate(x, y)
        c.rotate(angle)
        c.beginPath()
        c.moveTo(0, 0)
        c.quadraticCurveTo(length * 0.45, -length * 0.36, length, 0)
        c.quadraticCurveTo(length * 0.45, length * 0.36, 0, 0)
        c.fillStyle = JewelArt.metalGradient(c, 0, -length * 0.3, length * 0.4, length * 0.3, m)
        c.fill()
        outline(c, m, 0.016)
        c.beginPath()
        c.moveTo(length * 0.06, 0)
        c.lineTo(length * 0.9, 0)
        c.strokeStyle = "rgba(255,255,255,0.6)"
        c.lineWidth = 0.012
        c.stroke()
        c.restore()
    }

    /// L'anneau d'une bague, vu de trois quarts : la tranche devant, le dessus, l'intérieur au fond.
    private static func band(_ c: Canvas2D, _ m: String) {
        let cy = ringCenterY, h = 0.12, rx = 0.8, ry = 0.43, ix = 0.67, iy = 0.33
        func ellipse(_ y: Double, _ a: Double, _ b: Double) { c.ellipse(0, y, a, b, 0, 0, .pi * 2) }
        // La tranche extérieure : la silhouette, moins le dessus.
        c.save()
        c.beginPath()
        ellipse(cy, rx, ry)
        ellipse(cy + h, rx, ry)
        c.rect(-rx, cy, rx * 2, h)
        c.clip()
        c.beginPath()
        c.rect(-2, -2, 4, 4)
        ellipse(cy, rx, ry)
        c.fillStyle = JewelArt.metalGradient(c, -rx, 0, rx, 0, shadeColor(m, 0.16))
        c.fill("evenodd")
        c.restore()
        // L'intérieur, au fond du trou.
        c.save()
        c.beginPath()
        ellipse(cy, ix, iy)
        c.clip()
        c.beginPath()
        ellipse(cy, ix, iy)
        ellipse(cy + h, ix, iy)
        c.fillStyle = JewelArt.metalGradient(c, ix, 0, -ix, 0, shadeColor(m, 0.4))
        c.fill("evenodd")
        c.restore()
        // Le dessus.
        c.beginPath()
        ellipse(cy, rx, ry)
        ellipse(cy, ix, iy)
        c.fillStyle = JewelArt.metalGradient(c, -rx, cy - ry, rx, cy + ry, m)
        c.fill("evenodd")
        // Le contour, pour détacher l'anneau du fond.
        c.beginPath()
        c.ellipse(0, cy + h, rx, ry, 0, 0, .pi)
        c.strokeStyle = shadeColor(m, 0.55)
        c.lineWidth = 0.012
        c.stroke()
        for (a, b, alpha) in [(rx, ry, 0.9), (ix, iy, 0.6)] {
            c.beginPath()
            ellipse(cy, a, b)
            c.strokeStyle = "rgba(255,255,255,\(alpha))"
            c.lineWidth = 0.014
            c.stroke()
        }
    }
}
