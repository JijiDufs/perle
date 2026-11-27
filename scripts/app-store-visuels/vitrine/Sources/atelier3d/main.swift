// L'établi de sertissage (Workbench3DScene, RealityKit) et les créations de l'atelier (CreationArt) rendus sur le Mac,
// sans simulateur, avec le code de dessin de l'app (scripts/atelier/rendus.sh).
// usage : atelier3d <dossier> → établi ouvert, à moitié refermé, refermé, serti, vu du pli du Duo ; planche des 8 créations.
// Les perles montrées sont des exemples (formes et reflets variés) : dans l'app, ce sont celles du joueur.
import AppKit
import PearlCore
import RealityKit
import SwiftUI

let out = CommandLine.arguments[1]
let catalog = Catalog.shared

func pearl(_ id: String, _ shape: String, _ overtone: String, mark: String? = nil, seed: Double = 0.4) -> PearlLook {
    let type = catalog.pearl(id)
    return PearlLook(id: id, color: type.color, glow: type.glow, shape: shape, overtone: overtone,
                     overtoneColor: catalog.overtones[overtone]?.color, mark: mark, seed: seed)
}

struct Creation {
    var name: String
    var detail: String
    var look: CreationArt.Look
}

// Métaux de la webapp (src/core/atelier.ts).
let silver = "#d7dbe0", gold = "#e3b54d", roseGold = "#e9b19a", platinum = "#eef0f3"
let creations: [Creation] = [
    Creation(name: "Bague « Première lueur »", detail: "1 perle · argent",
             look: .init(recipeId: "premiere-lueur", type: "bague", metal: silver, pearls: [pearl("white", "ronde", "rose")])),
    Creation(name: "Boucles « Jumelles »", detail: "2 perles rosées · argent",
             look: .init(recipeId: "jumelles", type: "boucles", metal: silver, pearls: [pearl("rose", "goutte", "lavande"), pearl("rose", "goutte", "rose")])),
    Creation(name: "Bracelet « Marée basse »", detail: "3 perles blanches · argent",
             look: .init(recipeId: "maree-basse", type: "bracelet", metal: silver,
                         pearls: [pearl("white", "ronde", "bleute"), pearl("white", "cerclee", "creme"), pearl("white", "presque-ronde", "argente")])),
    Creation(name: "Broche « Baroque »", detail: "2 perles baroques · or",
             look: .init(recipeId: "baroque", type: "broche", metal: gold, pearls: [pearl("baroque", "baroque", "lavande"), pearl("baroque", "baroque", "arc-en-ciel", seed: 0.8)])),
    Creation(name: "Collier « Rivage »", detail: "7 perles blanches · or",
             look: .init(recipeId: "rivage", type: "collier", metal: gold, pearls: [
                 pearl("white", "ronde", "argente"), pearl("white", "presque-ronde", "creme"), pearl("white", "ronde", "rose"),
                 pearl("white", "ronde", "creme"), pearl("white", "bouton", "bleute"), pearl("white", "ronde", "argente"),
                 pearl("white", "cerclee", "creme"),
             ], cracked: [false, false, false, false, false, true, false])),
    Creation(name: "Collier « Aube rosée »", detail: "5 perles rosées · or rose",
             look: .init(recipeId: "aube-rosee", type: "collier", metal: roseGold, pearls: [
                 pearl("rose", "ronde", "creme"), pearl("rose", "goutte", "rose"), pearl("rose", "goutte", "arc-en-ciel"),
                 pearl("rose", "presque-ronde", "lavande"), pearl("rose", "ronde", "rose"),
             ])),
    Creation(name: "Bague « Nuit d’encre »", detail: "1 perle noire · platine",
             look: .init(recipeId: "nuit-encre", type: "bague", metal: platinum, pearls: [pearl("black", "ronde", "vert-paon")])),
    Creation(name: "Pendentif « Soleil »", detail: "1 perle dorée · or",
             look: .init(recipeId: "soleil", type: "pendentif", metal: gold, pearls: [pearl("golden", "ronde", "dore")])),
]
func creation(_ id: String) -> Creation { creations.first { $0.look.recipeId == id }! }

@MainActor func save(_ image: CGImage, _ name: String) {
    try! NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/\(name).png"))
    print(name)
}

/// Une création sur son velours, avec son ombre : ce que montrera la carte.
@MainActor func tile(_ context: inout GraphicsContext, _ item: Creation, in rect: CGRect, label: Bool) {
    let frame = Path(roundedRect: rect, cornerRadius: rect.width * 0.06)
    context.fill(frame, with: .radialGradient(Gradient(colors: [Color(hex: "#2a3a63"), Color(hex: "#0e1630")]),
                                              center: CGPoint(x: rect.midX, y: rect.midY - rect.height * 0.08), startRadius: 0, endRadius: rect.width * 0.75))
    context.stroke(frame, with: .color(Palette.gold.opacity(0.75)), lineWidth: max(1.5, rect.width * 0.006))
    let side = min(rect.width, rect.height - (label ? rect.width * 0.2 : 0)) * 0.86
    let center = CGPoint(x: rect.midX, y: rect.minY + (rect.height - (label ? rect.width * 0.2 : 0)) / 2)
    var shaded = context
    shaded.addFilter(.shadow(color: .black.opacity(0.55), radius: side * 0.02, x: side * 0.01, y: side * 0.025))
    shaded.drawLayer { layer in
        let c = Canvas2D(layer)
        c.translate(center.x, center.y)
        c.scale(side / 2, side / 2)
        CreationArt.draw(c, item.look)
    }
    guard label else { return }
    context.draw(Text(item.name).font(.system(size: rect.width * 0.062, weight: .semibold, design: .serif)).foregroundStyle(Color(hex: "#f6ecda")),
                 at: CGPoint(x: rect.midX, y: rect.maxY - rect.width * 0.17))
    context.draw(Text(item.detail).font(.system(size: rect.width * 0.045)).foregroundStyle(Palette.gold),
                 at: CGPoint(x: rect.midX, y: rect.maxY - rect.width * 0.085))
}

@MainActor func render(width: Double, height: Double, scale: CGFloat = 2, _ draw: @escaping (inout GraphicsContext, CGSize) -> Void) -> CGImage {
    let renderer = ImageRenderer(content: Canvas { context, size in draw(&context, size) }.frame(width: width, height: height))
    renderer.scale = scale
    return renderer.cgImage!
}

@MainActor func snapshot(_ view: ARView) async -> NSImage? {
    await withCheckedContinuation { done in view.snapshot(saveToHDR: false) { done.resume(returning: $0) } }
}

struct Shot {
    var name: String
    var recipe: String
    var closure: Double
    var done = false
    var view = Workbench3DScene.Viewpoint.thumb
    var size = CGSize(width: 430, height: 932)
}

let shots = [
    Shot(name: "etabli-1-ouvert", recipe: "rivage", closure: 0),
    Shot(name: "etabli-2-a-moitie-referme", recipe: "rivage", closure: 0.42),
    Shot(name: "etabli-3-presque-referme", recipe: "rivage", closure: 0.8),
    Shot(name: "etabli-4-referme", recipe: "rivage", closure: 1),
    Shot(name: "etabli-5-serti", recipe: "rivage", closure: 0, done: true),
    Shot(name: "etabli-6-bague-ouvert", recipe: "nuit-encre", closure: 0),
    Shot(name: "etabli-7-boucles-ouvert", recipe: "jumelles", closure: 0),
    Shot(name: "etabli-8-duo-pli", recipe: "rivage", closure: 0, view: .fold, size: CGSize(width: 900, height: 780)),
    Shot(name: "etabli-9-duo-serti", recipe: "rivage", closure: 0, done: true, view: .fold, size: CGSize(width: 900, height: 780)),
]

MainActor.assumeIsolated {
    // `atelier3d <dossier> refs` : chaque création seule, fond transparent, perles blanches rondes : les modèles donnés à
    // Kling pour refaire les montures en photo (scripts/atelier-planches).
    if CommandLine.arguments.count > 2, CommandLine.arguments[2] == "refs" {
        let white = catalog.pearl("white")
        for item in creations {
            var look = item.look
            look.pearls = look.pearls.map { _ in PearlLook(id: white.id, color: white.color, glow: white.glow, shape: "ronde") }
            look.cracked = []
            save(render(width: 600, height: 600, scale: 1) { context, _ in
                let c = Canvas2D(context)
                c.translate(300, 300)
                c.scale(272, 272)
                CreationArt.draw(c, look)
            }, "ref-\(look.recipeId)")
        }
        exit(0)
    }
    // Les créations : la planche des huit, et deux en grand.
    save(render(width: 880, height: 2060) { context, size in
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#0b1220")))
        for (i, item) in creations.enumerated() {
            let w = 400.0, h = 480.0
            tile(&context, item, in: CGRect(x: 30 + Double(i % 2) * (w + 20), y: 30 + Double(i / 2) * (h + 20), width: w, height: h), label: true)
        }
    }, "creations-planche")
    for id in ["rivage", "nuit-encre", "aube-rosee", "soleil"] {
        save(render(width: 600, height: 600) { context, size in
            tile(&context, creation(id), in: CGRect(origin: .zero, size: size).insetBy(dx: 12, dy: 12), label: false)
        }, "creation-\(id)")
    }

    let app = NSApplication.shared
    app.setActivationPolicy(.prohibited)
    Task { @MainActor in
        // Une fenêtre hors de l'écran : rien ne s'affiche, mais RealityKit dessine.
        let window = NSWindow(contentRect: NSRect(origin: CGPoint(x: -20000, y: -20000), size: shots[0].size), styleMask: [.borderless], backing: .buffered, defer: false)
        let view = ARView(frame: NSRect(origin: .zero, size: shots[0].size))
        window.contentView = view
        window.orderFrontRegardless()
        let scene = Workbench3DScene()
        scene.install(in: view)
        for shot in shots {
            window.setContentSize(shot.size)
            scene.update(closure: shot.closure, look: creation(shot.recipe).look, done: shot.done, view: shot.view, size: shot.size)
            try? await Task.sleep(for: .milliseconds(900))
            guard let image = await snapshot(view), let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { fatalError("pas d'image : \(shot.name)") }
            save(cg, shot.name)
        }
        exit(0)
    }
}
NSApplication.shared.run()
