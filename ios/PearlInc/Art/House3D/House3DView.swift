import RealityKit
import SwiftUI

/// La Maison de Rose à l'écran : le décor 2D (ciel, lagon, reflets), la scène 3D par-dessus, puis les halos.
/// `yaw` : degrés ajoutés au point de vue (le joueur fait tourner la Maison du doigt). Aucune règle de jeu ici.
struct House3DView: View {
    var look: HouseLook
    var yaw = 0.0
    /// Sans animation (« Réduire les animations ») : le décor reste fixe.
    var animated = true

    @State private var scene = House3DScene()

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            TimelineView(.animation(minimumInterval: 1 / 30, paused: !animated)) { timeline in
                let time = animated ? timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600) : 12
                ZStack {
                    Canvas { context, size in
                        scene.update(look: look, yaw: yaw, size: size)
                        scene.backdrop(size: size, time: time).draw(&context, size: size)
                    }
                    House3DStage(scene: scene, look: look, yaw: yaw, size: size)
                    Canvas { context, size in
                        scene.backdrop(size: size, time: time).drawOverlay(&context, size: size)
                    }
                    .allowsHitTesting(false)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// La scène RealityKit, sur fond transparent.
private struct House3DStage: UIViewRepresentable {
    let scene: House3DScene
    var look: HouseLook
    var yaw: Double
    var size: CGSize

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(.clear)
        view.backgroundColor = .clear
        view.isOpaque = false
        scene.install(in: view)
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {
        scene.update(look: look, yaw: yaw, size: size)
    }
}
