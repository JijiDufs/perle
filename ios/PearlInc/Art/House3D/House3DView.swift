import RealityKit
import SwiftUI

/// La Maison de Rose à l'écran : le décor 2D (ciel, lagon, reflets), la scène 3D par-dessus, puis les halos.
/// `yaw` : degrés ajoutés au point de vue (le joueur fait tourner la Maison du doigt) ; `focus` : la pièce dont on
/// s'approche ; `area` : où poser la Maison dans la vue (nil : le haut). Toucher une pièce appelle `onTapRoom`
/// (nil hors des pièces). Aucune règle de jeu ici.
struct House3DView: View {
    var look: HouseLook
    var yaw = 0.0
    var focus: House3DScene.Kind?
    var area: CGRect?
    /// Sans animation (« Réduire les animations ») : le décor reste fixe, la caméra saute à son cadre.
    var animated = true
    var onTapRoom: ((House3DScene.Kind?) -> Void)?

    @State private var scene = House3DScene()

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            TimelineView(.animation(minimumInterval: 1 / 30, paused: !animated)) { timeline in
                let time = animated ? timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600) : 12
                ZStack {
                    Canvas { context, size in
                        scene.update(look: look, yaw: yaw, focus: focus, area: area, size: size, time: animated ? time : nil)
                        scene.backdrop(size: size, time: time).draw(&context, size: size)
                    }
                    House3DStage(scene: scene)
                    Canvas { context, size in
                        scene.backdrop(size: size, time: time).drawOverlay(&context, size: size)
                    }
                    .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { point in onTapRoom?(scene.room(at: point, size: size)) }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// La scène RealityKit, sur fond transparent ; la caméra est réglée par le décor (`House3DScene.update`).
private struct House3DStage: UIViewRepresentable {
    let scene: House3DScene

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(.clear)
        view.backgroundColor = .clear
        view.isOpaque = false
        view.isUserInteractionEnabled = false
        scene.install(in: view)
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {}
}
