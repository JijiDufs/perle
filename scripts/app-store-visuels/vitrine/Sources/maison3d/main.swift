// La Maison de Rose (House3DScene, RealityKit, et son décor 2D HouseBackdropArt) rendue sur le Mac, sans simulateur,
// dans l'état voulu. La scène 3D est rendue sur fond noir puis sur fond blanc : l'écart donne sa transparence, et on
// la pose entre le décor et les halos, comme dans l'app (scripts/maison/rendus.sh).
// usage : maison3d <dossier> <largeur pt> <hauteur pt> <nom>=<étape>:<éléments séparés par des virgules | tout | rien>[:<angle>[:<pièce>]] …
//         → <dossier>/<nom>.png (× 2)
import AppKit
import PearlCore
import RealityKit
import SwiftUI

let args = CommandLine.arguments
let out = args[1]
let size = CGSize(width: Double(args[2])!, height: Double(args[3])!)

struct Shot {
    var name: String
    var look: HouseLook
    var yaw: Double
    var focus: House3DScene.Kind?
}

let shots: [Shot] = args.dropFirst(4).map { spec in
    let parts = spec.split(separator: "=", maxSplits: 1).map(String.init)
    let fields = parts[1].split(separator: ":", omittingEmptySubsequences: false).map(String.init)
    let restored: Set<HouseFeature> = switch fields[1] {
    case "tout": Set(HouseFeature.allCases)
    case "rien": []
    default: Set(fields[1].split(separator: ",").map { HouseFeature(rawValue: String($0))! })
    }
    return Shot(name: parts[0], look: HouseLook(restored: restored, stage: Int(fields[0])!, showcaseHex: "#e2b04a"),
                yaw: fields.count > 2 ? Double(fields[2])! : 0, focus: fields.count > 3 ? House3DScene.Kind(rawValue: fields[3])! : nil)
}

@MainActor func snapshot(_ view: ARView) async -> NSImage? {
    await withCheckedContinuation { done in view.snapshot(saveToHDR: false) { done.resume(returning: $0) } }
}

/// Les pixels d'une image, en RGBA.
func pixels(_ image: NSImage) -> (data: [UInt8], width: Int, height: Int) {
    guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { fatalError("image illisible") }
    var data = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
    let context = CGContext(data: &data, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
    return (data, cg.width, cg.height)
}

/// La scène détourée : sur noir, la couleur est déjà multipliée par l'opacité ; l'opacité est 1 − (blanc − noir).
func cutout(black: NSImage, white: NSImage) -> CGImage {
    var (b, w, h) = pixels(black)
    let (o, _, _) = pixels(white)
    for i in stride(from: 0, to: b.count, by: 4) {
        let gap = (Int(o[i]) - Int(b[i]) + Int(o[i + 1]) - Int(b[i + 1]) + Int(o[i + 2]) - Int(b[i + 2])) / 3
        let alpha = UInt8(min(255, max(0, 255 - gap)))
        b[i + 3] = alpha
        for k in 0..<3 { b[i + k] = min(b[i + k], alpha) }
    }
    return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                   bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: CGDataProvider(data: Data(b) as CFData)!,
                   decode: nil, shouldInterpolate: true, intent: .defaultIntent)!
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.prohibited)
    // Une fenêtre hors de l'écran : rien ne s'affiche, mais RealityKit dessine.
    let window = NSWindow(contentRect: NSRect(origin: CGPoint(x: -20000, y: -20000), size: size), styleMask: [.borderless], backing: .buffered, defer: false)
    let view = ARView(frame: NSRect(origin: .zero, size: size))
    window.contentView = view
    window.orderFrontRegardless()
    let scene = House3DScene()
    scene.install(in: view)
    Task { @MainActor in
        for shot in shots {
            scene.update(look: shot.look, yaw: shot.yaw, focus: shot.focus, size: size)
            var sides: [NSImage] = []
            for color in [NSColor.black, .white] {
                view.environment.background = .color(color)
                try? await Task.sleep(for: .milliseconds(700))
                guard let image = await snapshot(view) else { fatalError("pas d'image : \(shot.name)") }
                sides.append(image)
            }
            let model = Image(decorative: cutout(black: sides[0], white: sides[1]), scale: 1)
            let backdrop = scene.backdrop(size: size, time: 12.3)
            let renderer = ImageRenderer(content: Canvas { context, size in
                backdrop.draw(&context, size: size)
                context.draw(model, in: CGRect(origin: .zero, size: size))
                backdrop.drawOverlay(&context, size: size)
            }.frame(width: size.width, height: size.height))
            renderer.scale = 2
            guard let image = renderer.cgImage, let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
            else { fatalError("rendu impossible : \(shot.name)") }
            try! png.write(to: URL(fileURLWithPath: "\(out)/\(shot.name).png"))
            print(shot.name)
        }
        exit(0)
    }
}
NSApplication.shared.run()
