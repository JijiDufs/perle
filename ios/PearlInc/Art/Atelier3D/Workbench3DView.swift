import RealityKit
import SwiftUI


/// L'établi de sertissage dans l'app (voir `Workbench3DScene`) : la vue montre une fermeture, des perles posées ou
/// non, une monture, un bijou serti. Aucune règle de jeu ici.
struct Workbench3DView: UIViewRepresentable {
    /// 0 ouverte, 1 refermée.
    var closure: Double
    /// La création à faire ; `look.pearls` : une perle par emplacement.
    var look: CreationArt.Look
    /// Les emplacements déjà remplis.
    var placed: [Bool]
    var mount: Bool
    var done: Bool
    var viewpoint = Workbench3DScene.Viewpoint.thumb
    /// Taille de la vue, et où y tenir la presse.
    var size: CGSize
    var area: CGRect
    /// Où tombent les emplacements à l'écran : rappelé quand ils bougent (taille, recette), pour le glisser-déposer.
    var onLayout: (Workbench3DLayout) -> Void

    func makeCoordinator() -> Workbench3DScene { Workbench3DScene() }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.isUserInteractionEnabled = false
        context.coordinator.install(in: view)
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {
        guard size.width > 1, size.height > 1 else { return }
        context.coordinator.update(closure: closure, look: look, placed: placed, mount: mount, done: done, view: viewpoint, size: size, area: area)
        let layout = context.coordinator.layout(size: size)
        guard layout != context.coordinator.reported else { return }
        context.coordinator.reported = layout
        DispatchQueue.main.async { onLayout(layout) }
    }
}
