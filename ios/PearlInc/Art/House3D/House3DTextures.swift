import RealityKit
import SwiftUI

/// Les matières de la Maison, dessinées par code (Canvas2D) puis posées sur les volumes : bois, tuiles, papiers
/// peints, enseigne, porte, fenêtres, tableaux. Chaque image est faite une fois, puis gardée.
extension House3DScene {
    private static var textures: [String: TextureResource] = [:]

    private static func texture(_ key: String, _ w: Double, _ h: Double, opaque: Bool = true, _ draw: @escaping (Canvas2D) -> Void) -> TextureResource? {
        if let texture = textures[key] { return texture }
        let renderer = ImageRenderer(content: Canvas { context, _ in draw(Canvas2D(context)) }.frame(width: w, height: h))
        renderer.scale = 1
        renderer.isOpaque = opaque
        guard let image = renderer.cgImage.flatMap({ opaque ? $0 : straightAlpha($0) }),
              let texture = try? TextureResource.generate(from: image, options: .init(semantic: .color)) else { return nil }
        textures[key] = texture
        return texture
    }

    /// RealityKit lit les couleurs comme non prémultipliées (même conversion que l'écrin 3D).
    private static func straightAlpha(_ image: CGImage) -> CGImage? {
        let w = image.width, h = image.height
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        guard let context = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        for i in stride(from: 0, to: pixels.count, by: 4) where pixels[i + 3] > 0 && pixels[i + 3] < 255 {
            let a = Int(pixels[i + 3])
            for k in 0..<3 { pixels[i + k] = UInt8(min(255, Int(pixels[i + k]) * 255 / a)) }
        }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4, space: space,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), provider: provider,
                       decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    /// Hasard déterministe : les matières sont les mêmes d'une fois sur l'autre.
    private static func seeded(_ seed: Int64) -> () -> Double {
        var s = seed
        return {
            s = (s * 16807) % 2_147_483_647
            return Double(s) / 2_147_483_647
        }
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> String { "rgba(\(r.rounded()),\(g.rounded()),\(b.rounded()),\(a))" }

    // MARK: - Bois et tuiles (presque blancs : la couleur vient de la matière)

    /// Planches à clin, huit par image ; usées : plus inégales, tachées.
    static func planks(worn: Bool) -> TextureResource? {
        texture(worn ? "planks-worn" : "planks", 512, 512) { c in
            let rand = seeded(worn ? 7 : 3)
            let rows = 8, h = 512.0 / 8
            for row in 0..<rows {
                let y = Double(row) * h
                let v = 205 + rand() * 45 - (worn ? rand() * 55 : 0)
                c.fillStyle = rgb(v, v, v * 0.985)
                c.fillRect(0, y, 512, h)
                for _ in 0..<(worn ? 16 : 9) {
                    c.fillStyle = rgb(70, 60, 50, 0.05 + rand() * 0.08)
                    c.fillRect(rand() * 512 - 60, y + 4 + rand() * (h - 10), 60 + rand() * 200, 1.5)
                }
                c.fillStyle = rgb(255, 255, 255, 0.3)
                c.fillRect(0, y, 512, 2.5)
                let shadow = c.createLinearGradient(0, y + h - 9, 0, y + h)
                shadow.addColorStop(0, rgb(0, 0, 0, 0))
                shadow.addColorStop(1, rgb(0, 0, 0, 0.42))
                c.fillStyle = shadow
                c.fillRect(0, y + h - 9, 512, 9)
                let joint = rand() * 500
                c.fillStyle = rgb(0, 0, 0, 0.32)
                c.fillRect(joint, y, 2.5, h)
                c.fillStyle = rgb(40, 40, 40, 0.5)
                for nail in [joint - 9, joint + 11] {
                    c.beginPath()
                    c.arc(nail, y + h * 0.5, 1.8, 0, .pi * 2)
                    c.fill()
                }
                guard worn else { continue }
                for _ in 0..<2 {
                    c.fillStyle = rgb(50, 62, 56, 0.16)
                    c.beginPath()
                    c.ellipse(rand() * 512, y + rand() * h, 30 + rand() * 50, 8 + rand() * 10, 0, 0, .pi * 2)
                    c.fill()
                }
            }
        }
    }

    /// Tuiles en écaille ; usées : quelques-unes manquent, de la mousse.
    static func shingles(worn: Bool) -> TextureResource? {
        texture(worn ? "shingles-worn" : "shingles", 512, 512) { c in
            let rand = seeded(worn ? 21 : 9)
            c.fillStyle = "#5a5a5a"
            c.fillRect(0, 0, 512, 512)
            // Du bas de l'image vers le haut : chaque rang recouvre le haut du rang d'en dessous.
            for row in stride(from: 8, through: -1, by: -1) {
                let y = Double(row) * 64
                for i in -1..<9 {
                    let x = Double(i) * 64 + (row % 2 == 0 ? 0 : 32)
                    let missing = worn && rand() < 0.09
                    let v = missing ? 70 : 190 + rand() * 62
                    c.beginPath()
                    c.moveTo(x + 1.5, y - 2)
                    c.lineTo(x + 62.5, y - 2)
                    c.lineTo(x + 62.5, y + 46)
                    c.quadraticCurveTo(x + 32, y + 80, x + 1.5, y + 46)
                    c.closePath()
                    c.fillStyle = rgb(v, v, v)
                    c.fill()
                    c.strokeStyle = rgb(0, 0, 0, 0.4)
                    c.lineWidth = 2.5
                    c.stroke()
                    c.fillStyle = rgb(255, 255, 255, missing ? 0 : 0.14)
                    c.fillRect(x + 6, y + 4, 52, 5)
                    if worn && rand() < 0.16 {
                        c.fillStyle = rgb(110, 150, 90, 0.5)
                        c.beginPath()
                        c.ellipse(x + 20 + rand() * 24, y + 30, 14, 9, 0, 0, .pi * 2)
                        c.fill()
                    }
                }
            }
        }
    }

    // MARK: - Intérieurs

    /// Papier peint à rayures et petites perles, lambris en bas ; une rayure par image, toute la hauteur du mur.
    static func wallpaper(_ style: RoomStyle) -> TextureResource? {
        texture("paper \(style.wall)", 128, 512) { c in
            c.fillStyle = style.wall
            c.fillRect(0, 0, 128, 512)
            c.fillStyle = tintColor(style.wall, 0.1)
            c.fillRect(32, 0, 64, 512)
            let accent = CSSColor(style.accent)
            c.fillStyle = rgb(accent.r, accent.g, accent.b, 0.55)
            for x in [30.0, 95] { c.fillRect(x, 0, 3, 512) }
            for y in stride(from: 40.0, to: 340, by: 76) {
                c.beginPath()
                c.arc(64, y, 6, 0, .pi * 2)
                c.fill()
                c.beginPath()
                c.arc(0, y + 38, 4, 0, .pi * 2)
                c.arc(128, y + 38, 4, 0, .pi * 2)
                c.fill()
            }
            // Corniche, cimaise, lambris à panneau, plinthe.
            c.fillStyle = tintColor(style.wall, 0.28)
            c.fillRect(0, 0, 128, 12)
            let top = 512 * 0.67
            c.fillStyle = style.wainscot
            c.fillRect(0, top, 128, 512 - top)
            c.fillStyle = tintColor(style.wainscot, 0.22)
            c.fillRect(0, top - 5, 128, 12)
            c.strokeStyle = shadeColor(style.wainscot, 0.2)
            c.lineWidth = 4
            c.beginPath()
            c.rect(16, top + 26, 96, 512 - top - 60)
            c.stroke()
            c.fillStyle = shadeColor(style.wainscot, 0.24)
            c.fillRect(0, 494, 128, 18)
        }
    }

    /// Damier de marbre du salon.
    static func marble() -> TextureResource? {
        texture("marble", 256, 256) { c in
            let rand = seeded(4)
            for (i, hex) in ["#f4efe4", "#c7c1b6", "#c7c1b6", "#f4efe4"].enumerated() {
                c.fillStyle = hex
                c.fillRect(Double(i % 2) * 128, Double(i / 2) * 128, 128, 128)
            }
            c.strokeStyle = rgb(120, 115, 110, 0.25)
            c.lineWidth = 1.5
            for _ in 0..<14 {
                let x = rand() * 256, y = rand() * 256
                c.beginPath()
                c.moveTo(x, y)
                c.quadraticCurveTo(x + 30, y + rand() * 40 - 20, x + 60 + rand() * 40, y + rand() * 50 - 25)
                c.stroke()
            }
        }
    }

    static func rug(_ hex: String) -> TextureResource? {
        texture("rug \(hex)", 384, 200) { c in
            c.fillStyle = hex
            c.fillRect(0, 0, 384, 200)
            c.strokeStyle = "#e8c98c"
            c.lineWidth = 6
            c.beginPath()
            c.rect(14, 14, 356, 172)
            c.stroke()
            c.lineWidth = 2
            c.beginPath()
            c.rect(28, 28, 328, 144)
            c.stroke()
            c.fillStyle = tintColor(hex, 0.18)
            c.beginPath()
            c.ellipse(192, 100, 96, 44, 0, 0, .pi * 2)
            c.fill()
            c.fillStyle = "#e8c98c"
            c.beginPath()
            c.arc(192, 100, 12, 0, .pi * 2)
            c.fill()
            // Franges.
            c.fillStyle = rgb(255, 245, 220, 0.5)
            for y in stride(from: 4.0, to: 200, by: 8) {
                c.fillRect(0, y, 8, 3)
                c.fillRect(376, y, 8, 3)
            }
        }
    }

    // MARK: - Enseigne, porte, fenêtres

    enum SignKind { case faded, rose, pearlInc }

    static func sign(_ kind: SignKind) -> TextureResource? {
        texture("sign \(kind)", 860, 215, opaque: false) { c in
            func board(_ top: String, _ bottom: String, _ line: String) {
                let g = c.createLinearGradient(0, 0, 0, 215)
                g.addColorStop(0, top)
                g.addColorStop(1, bottom)
                c.fillStyle = g
                c.beginPath()
                c.moveTo(24, 4)
                c.arcTo(856, 4, 856, 211, 22)
                c.arcTo(856, 211, 4, 211, 22)
                c.arcTo(4, 211, 4, 4, 22)
                c.arcTo(4, 4, 856, 4, 22)
                c.closePath()
                c.fill()
                c.strokeStyle = line
                c.lineWidth = 7
                c.stroke()
                c.lineWidth = 2.5
                c.beginPath()
                c.rect(22, 22, 816, 171)
                c.stroke()
            }
            switch kind {
            case .pearlInc:
                board("#27395a", "#111b2e", "#e3c070")
                c.fillStyle = "#f0cf7a"
                c.setFont(size: 104, weight: 400, serif: true)
                c.fillText("PEARL INC.", 430, 92)
                c.setFont(size: 30, weight: 600, serif: false)
                c.fillText("J O A I L L I E R S", 430, 168)
            case .rose:
                board("#fff3d4", "#e2c48a", "#c9a25a")
                c.fillStyle = "#7a3b4a"
                c.setFont(size: 92, weight: 700, serif: true)
                c.fillText("MAISON ROSE", 430, 92)
                c.fillStyle = "#8a6a48"
                c.setFont(size: 30, weight: 600, serif: false)
                c.fillText("P E R L E S   F I N E S", 430, 166)
                c.fillStyle = "#f2b6c6"
                for x in [70.0, 790] {
                    c.beginPath()
                    c.arc(x, 166, 13, 0, .pi * 2)
                    c.fill()
                }
            case .faded:
                // La peinture a passé : il manque des lettres.
                board("#9a968c", "#6a6c68", "#55595a")
                c.fillStyle = rgb(40, 46, 48, 0.6)
                c.setFont(size: 92, weight: 700, serif: true)
                c.fillText("M  IS  N   R   SE", 430, 92)
                c.fillStyle = rgb(40, 46, 48, 0.35)
                c.setFont(size: 30, weight: 600, serif: false)
                c.fillText("P E R L     F I N E", 430, 166)
                let rand = seeded(13)
                c.fillStyle = rgb(60, 64, 62, 0.25)
                for _ in 0..<9 {
                    c.beginPath()
                    c.ellipse(rand() * 860, rand() * 215, 30 + rand() * 60, 8 + rand() * 14, 0, 0, .pi * 2)
                    c.fill()
                }
            }
        }
    }

    /// La porte : repeinte, avec son carreau éclairé ; ou sombre, avant que les planches ne tombent.
    static func door(open: Bool, paint: String) -> TextureResource? {
        texture("door \(open) \(paint)", 256, 512) { c in
            guard open else {
                c.fillStyle = "#3a3330"
                c.fillRect(0, 0, 256, 512)
                c.fillStyle = rgb(0, 0, 0, 0.35)
                for x in stride(from: 50.0, to: 256, by: 52) { c.fillRect(x, 0, 4, 512) }
                return
            }
            c.fillStyle = paint
            c.fillRect(0, 0, 256, 512)
            c.strokeStyle = shadeColor(paint, 0.25)
            c.lineWidth = 6
            for (y, h) in [(290.0, 190.0)] {
                c.beginPath()
                c.rect(34, y, 82, h)
                c.rect(140, y, 82, h)
                c.stroke()
            }
            // Le carreau, éclairé de l'intérieur.
            let glow = c.createLinearGradient(0, 40, 0, 250)
            glow.addColorStop(0, "#fff0c0")
            glow.addColorStop(1, "#ffb860")
            c.fillStyle = glow
            c.fillRect(40, 44, 176, 206)
            c.strokeStyle = tintColor(paint, 0.3)
            c.lineWidth = 8
            c.beginPath()
            c.rect(40, 44, 176, 206)
            c.moveTo(128, 44)
            c.lineTo(128, 250)
            c.moveTo(40, 147)
            c.lineTo(216, 147)
            c.stroke()
        }
    }

    enum WindowKind { case lit, dark, dusk, shut, roundDusk, roundDark }

    static func window(_ kind: WindowKind) -> TextureResource? {
        let round = kind == .roundDusk || kind == .roundDark
        return texture("window \(kind)", 256, round ? 256 : 320, opaque: !round) { c in
            let h = round ? 256.0 : 320.0
            func pane() {
                let g = c.createLinearGradient(0, 0, 0, h)
                switch kind {
                case .lit:
                    g.addColorStop(0, "#fff2c8")
                    g.addColorStop(1, "#ffb25a")
                case .dusk, .roundDusk:
                    g.addColorStop(0, "#3a4a8a")
                    g.addColorStop(0.55, "#d98a9a")
                    g.addColorStop(1, "#ffc48a")
                default:
                    g.addColorStop(0, "#27333c")
                    g.addColorStop(1, "#141c24")
                }
                c.fillStyle = g
            }
            if round {
                pane()
                c.beginPath()
                c.arc(128, 128, 112, 0, .pi * 2)
                c.fill()
                c.strokeStyle = "#e2d3b0"
                c.lineWidth = 18
                c.stroke()
                c.lineWidth = 8
                c.beginPath()
                c.moveTo(128, 16)
                c.lineTo(128, 240)
                c.moveTo(16, 128)
                c.lineTo(240, 128)
                c.stroke()
                return
            }
            if kind == .shut {
                // Volets clos, lames de bois.
                c.fillStyle = "#6a5a4a"
                c.fillRect(0, 0, 256, h)
                c.fillStyle = rgb(0, 0, 0, 0.3)
                for y in stride(from: 18.0, to: h, by: 22) { c.fillRect(14, y, 228, 5) }
                c.fillRect(125, 0, 6, h)
            } else {
                pane()
                c.fillRect(0, 0, 256, h)
                if kind == .dusk {
                    c.fillStyle = rgb(255, 235, 200, 0.9)
                    c.beginPath()
                    c.arc(180, h * 0.72, 16, 0, .pi * 2)
                    c.fill()
                }
            }
            c.strokeStyle = "#f3e8d0"
            c.lineWidth = 20
            c.beginPath()
            c.rect(10, 10, 236, h - 20)
            c.stroke()
            guard kind != .shut else { return }
            c.lineWidth = 8
            c.beginPath()
            c.moveTo(128, 10)
            c.lineTo(128, h - 10)
            c.moveTo(10, h * 0.42)
            c.lineTo(246, h * 0.42)
            c.stroke()
        }
    }

    // MARK: - Objets au mur

    /// Panneau à outils : garni, ou seulement les traces des outils disparus.
    static func toolboard(tools: Bool) -> TextureResource? {
        texture("tools \(tools)", 640, 260) { c in
            c.fillStyle = tools ? "#b08a5e" : "#6e5a48"
            c.fillRect(0, 0, 640, 260)
            c.fillStyle = rgb(0, 0, 0, 0.12)
            for x in stride(from: 20.0, to: 640, by: 30) {
                for y in stride(from: 20.0, to: 260, by: 30) {
                    c.beginPath()
                    c.arc(x, y, 3, 0, .pi * 2)
                    c.fill()
                }
            }
            c.strokeStyle = shadeColor(tools ? "#b08a5e" : "#6e5a48", 0.35)
            c.lineWidth = 10
            c.beginPath()
            c.rect(5, 5, 630, 250)
            c.stroke()
            let ink = tools ? "#2b2b30" : rgb(40, 34, 30, 0.35)
            let handle = tools ? "#a8432f" : rgb(40, 34, 30, 0.35)
            c.lineCap = "round"
            // Marteau.
            c.strokeStyle = handle
            c.lineWidth = 12
            c.beginPath()
            c.moveTo(90, 80)
            c.lineTo(90, 215)
            c.stroke()
            c.fillStyle = ink
            c.fillRect(55, 50, 80, 30)
            // Pince.
            c.strokeStyle = ink
            c.lineWidth = 9
            c.beginPath()
            c.moveTo(190, 50)
            c.lineTo(205, 120)
            c.moveTo(225, 50)
            c.lineTo(205, 120)
            c.stroke()
            c.strokeStyle = handle
            c.beginPath()
            c.moveTo(205, 120)
            c.lineTo(185, 215)
            c.moveTo(205, 120)
            c.lineTo(228, 215)
            c.stroke()
            // Lime, poinçon.
            c.strokeStyle = ink
            c.lineWidth = 11
            for x in [300.0, 350] {
                c.beginPath()
                c.moveTo(x, 50)
                c.lineTo(x, 150)
                c.stroke()
            }
            c.strokeStyle = handle
            c.lineWidth = 16
            for x in [300.0, 350] {
                c.beginPath()
                c.moveTo(x, 160)
                c.lineTo(x, 210)
                c.stroke()
            }
            // Loupe.
            c.strokeStyle = ink
            c.lineWidth = 9
            c.beginPath()
            c.arc(450, 95, 38, 0, .pi * 2)
            c.stroke()
            c.beginPath()
            c.moveTo(450, 135)
            c.lineTo(450, 215)
            c.stroke()
            if tools {
                c.fillStyle = rgb(200, 235, 240, 0.5)
                c.beginPath()
                c.arc(450, 95, 34, 0, .pi * 2)
                c.fill()
            }
            // Scie.
            c.fillStyle = ink
            c.beginPath()
            c.moveTo(530, 60)
            c.lineTo(600, 60)
            c.lineTo(590, 190)
            c.lineTo(545, 190)
            c.closePath()
            c.fill()
            c.fillStyle = handle
            c.fillRect(535, 190, 62, 28)
        }
    }

    /// Le portrait de Rose : chignon blanc, châle rose, collier de perles ; terni tant que sa lettre n'est pas lue.
    static func portrait(clean: Bool) -> TextureResource? {
        texture("portrait \(clean)", 220, 280) { c in
            c.fillStyle = "#c9a25a"
            c.fillRect(0, 0, 220, 280)
            c.strokeStyle = "#8a6420"
            c.lineWidth = 5
            c.beginPath()
            c.rect(8, 8, 204, 264)
            c.stroke()
            let back = c.createRadialGradient(110, 120, 10, 110, 140, 150)
            back.addColorStop(0, "#f0e2c8")
            back.addColorStop(1, "#b89a78")
            c.fillStyle = back
            c.fillRect(22, 22, 176, 236)
            // Châle, cou, visage, chignon.
            c.fillStyle = "#c8607a"
            c.beginPath()
            c.moveTo(22, 258)
            c.quadraticCurveTo(40, 176, 110, 172)
            c.quadraticCurveTo(180, 176, 198, 258)
            c.closePath()
            c.fill()
            c.fillStyle = "#e9c4a6"
            c.fillRect(96, 150, 28, 34)
            c.beginPath()
            c.ellipse(110, 122, 34, 42, 0, 0, .pi * 2)
            c.fill()
            c.fillStyle = "#eeeae4"
            c.beginPath()
            c.ellipse(110, 96, 40, 28, 0, .pi, .pi * 2)
            c.fill()
            c.beginPath()
            c.arc(110, 66, 20, 0, .pi * 2)
            c.fill()
            c.fillStyle = "#5a4034"
            for x in [97.0, 123] {
                c.beginPath()
                c.arc(x, 122, 3, 0, .pi * 2)
                c.fill()
            }
            c.strokeStyle = "#a8605a"
            c.lineWidth = 2.5
            c.beginPath()
            c.arc(110, 132, 12, 0.25, .pi - 0.25)
            c.stroke()
            c.fillStyle = "#fbf7ef"
            for k in 0..<9 {
                let a = Double.pi * (0.12 + 0.76 * Double(k) / 8)
                c.beginPath()
                c.arc(110 - cos(a) * 30, 176 + sin(a) * 16, 4.5, 0, .pi * 2)
                c.fill()
            }
            if !clean {
                c.fillStyle = rgb(70, 72, 74, 0.72)
                c.fillRect(0, 0, 220, 280)
            }
        }
    }

    static func books() -> TextureResource? {
        texture("books", 170, 480) { c in
            let rand = seeded(31)
            c.fillStyle = "#2e1c14"
            c.fillRect(0, 0, 170, 480)
            for shelf in 0..<4 {
                let base = Double(shelf + 1) * 120 - 8
                var x = 6.0
                while x < 156 {
                    let w = 10 + rand() * 12, h = 70 + rand() * 30
                    c.fillStyle = ["#9a3442", "#35658a", "#d0a85e", "#40745a", "#6a4a80", "#e8dcc4"][Int(rand() * 6)]
                    c.fillRect(x, base - h, w - 1.5, h)
                    c.fillStyle = rgb(255, 235, 190, 0.45)
                    c.fillRect(x + 1, base - h + 10, w - 3.5, 3)
                    x += w
                }
                c.fillStyle = "#6a4430"
                c.fillRect(0, base, 170, 8)
            }
        }
    }

    /// Le carnet de Rose, ouvert : lignes d'écriture et croquis d'un collier.
    static func notebook() -> TextureResource? {
        texture("notebook", 320, 192) { c in
            c.fillStyle = "#f6ecd6"
            c.fillRect(0, 0, 320, 192)
            c.fillStyle = rgb(120, 90, 50, 0.35)
            c.fillRect(157, 0, 6, 192)
            c.strokeStyle = rgb(70, 60, 90, 0.55)
            c.lineWidth = 3
            for y in stride(from: 30.0, to: 170, by: 24) {
                c.beginPath()
                c.moveTo(18, y)
                c.lineTo(140 - (y.truncatingRemainder(dividingBy: 48) == 6 ? 40 : 0), y)
                c.stroke()
            }
            c.strokeStyle = rgb(150, 60, 80, 0.8)
            c.beginPath()
            c.arc(240, 70, 52, 0.2, .pi - 0.2)
            c.stroke()
            c.fillStyle = "#c9a25a"
            for k in 0..<7 {
                let a = 0.2 + (Double.pi - 0.4) * Double(k) / 6
                c.beginPath()
                c.arc(240 + cos(a) * 52, 70 + sin(a) * 52, 7, 0, .pi * 2)
                c.fill()
            }
        }
    }

    /// Filets de pêche pendus au mur, avec leurs flotteurs.
    static func net() -> TextureResource? {
        texture("net", 256, 256, opaque: false) { c in
            c.strokeStyle = rgb(225, 205, 160, 0.75)
            c.lineWidth = 2
            for k in stride(from: -256.0, to: 256, by: 26) {
                c.beginPath()
                c.moveTo(k, 0)
                c.quadraticCurveTo(k + 150, 110, k + 236, 256)
                c.stroke()
                c.beginPath()
                c.moveTo(k + 256, 0)
                c.quadraticCurveTo(k + 110, 110, k + 20, 256)
                c.stroke()
            }
            c.strokeStyle = "#8a6a44"
            c.lineWidth = 7
            c.beginPath()
            c.moveTo(0, 5)
            c.lineTo(256, 5)
            c.stroke()
            for (i, x) in [36.0, 112, 196].enumerated() {
                c.fillStyle = ["#e0705a", "#f3e8d0", "#3f9a8a"][i]
                c.beginPath()
                c.ellipse(x, 22, 16, 11, 0, 0, .pi * 2)
                c.fill()
            }
        }
    }

    /// Toile d'araignée, accrochée dans le coin haut gauche de l'image.
    static func cobweb() -> TextureResource? {
        texture("cobweb", 256, 256, opaque: false) { c in
            c.strokeStyle = rgb(235, 238, 240, 0.75)
            c.lineWidth = 2
            for k in 0...5 {
                let a = Double(k) / 5 * .pi / 2
                c.beginPath()
                c.moveTo(0, 0)
                c.lineTo(cos(a) * 250, sin(a) * 250)
                c.stroke()
            }
            for r in [60.0, 110, 165, 225] {
                c.beginPath()
                for k in 0...5 {
                    let a = Double(k) / 5 * .pi / 2, sag = k == 0 ? 1.0 : 0.9
                    if k == 0 {
                        c.moveTo(r, 0)
                    } else {
                        let prev = Double(k - 1) / 5 * .pi / 2, mid = (a + prev) / 2
                        c.quadraticCurveTo(cos(mid) * r * sag * 0.9, sin(mid) * r * sag * 0.9, cos(a) * r, sin(a) * r)
                    }
                }
                c.stroke()
            }
        }
    }

    /// Le monogramme doré du salon.
    static func monogram() -> TextureResource? {
        texture("monogram", 256, 256, opaque: false) { c in
            c.strokeStyle = "#e3c070"
            c.lineWidth = 10
            c.beginPath()
            c.arc(128, 128, 112, 0, .pi * 2)
            c.stroke()
            c.lineWidth = 3
            c.beginPath()
            c.arc(128, 128, 96, 0, .pi * 2)
            c.stroke()
            c.fillStyle = "#f0cf7a"
            c.setFont(size: 150, weight: 400, serif: true)
            c.fillText("P", 128, 128)
        }
    }

    enum PaintingKind { case lagoon, pearl }

    /// Tableaux du musée : le lagon au couchant, et une perle sur fond sombre.
    static func painting(_ kind: PaintingKind) -> TextureResource? {
        texture("painting \(kind)", 320, 400) { c in
            c.fillStyle = "#c9a25a"
            c.fillRect(0, 0, 320, 400)
            c.strokeStyle = "#8a6420"
            c.lineWidth = 6
            c.beginPath()
            c.rect(10, 10, 300, 380)
            c.stroke()
            switch kind {
            case .lagoon:
                let sky = c.createLinearGradient(0, 30, 0, 210)
                sky.addColorStop(0, "#3a4a8a")
                sky.addColorStop(1, "#ffc48a")
                c.fillStyle = sky
                c.fillRect(30, 30, 260, 180)
                let sea = c.createLinearGradient(0, 210, 0, 370)
                sea.addColorStop(0, "#5fc0bc")
                sea.addColorStop(1, "#0f5f70")
                c.fillStyle = sea
                c.fillRect(30, 210, 260, 160)
                c.fillStyle = "#fff0c8"
                c.beginPath()
                c.arc(200, 196, 22, .pi, .pi * 2)
                c.fill()
                c.fillStyle = "#3a2a30"
                c.fillRect(96, 250, 70, 9)
                c.beginPath()
                c.moveTo(128, 180)
                c.lineTo(128, 250)
                c.lineTo(166, 250)
                c.closePath()
                c.fill()
            case .pearl:
                let back = c.createRadialGradient(160, 190, 10, 160, 200, 220)
                back.addColorStop(0, "#3a3a5a")
                back.addColorStop(1, "#12121e")
                c.fillStyle = back
                c.fillRect(30, 30, 260, 340)
                let pearl = c.createRadialGradient(132, 160, 6, 160, 200, 92)
                pearl.addColorStop(0, "#ffffff")
                pearl.addColorStop(0.5, "#e9dfe6")
                pearl.addColorStop(1, "#8a7f96")
                c.fillStyle = pearl
                c.beginPath()
                c.arc(160, 200, 84, 0, .pi * 2)
                c.fill()
            }
        }
    }
}
