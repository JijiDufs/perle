// swift-tools-version:5.9
// Outils des visuels App Store : `vitrine` (partie de démonstration cohérente, pour seed.py) et `art`
// (dessin haute définition avec le code de l'app, pour render.sh), `scenes` (ouvertures image par image pour la vidéo de lancement), `huitre3d` (l'huître et l'écrin 3D, pour le site).
import PackageDescription
let package = Package(name: "vitrine", platforms: [.macOS("15.0")],
  dependencies: [.package(path: "../../../ios/PearlCore")],
  targets: [
    .executableTarget(name: "vitrine", dependencies: [.product(name: "PearlCore", package: "PearlCore")]),
    // Art/ : lien vers ios/PearlInc/Art (le dessin du jeu), sans ce qui ne sert qu'à l'écran de l'app.
    .executableTarget(name: "art", dependencies: [.product(name: "PearlCore", package: "PearlCore")],
                      exclude: ["Art/LagoonBackground.swift", "Art/CardStyle.swift", "Art/Oyster3D", "Art/Ecrin3D", "Art/House3D", "Art/Atelier3D",
                                "Art/PearlPhotos", "Art/JewelPhotos", "Art/FindPhotos", "Art/CreationPhotos", "Art/thief-fish.png"]),
    // Ouvertures (huîtres, écrins ; iPhone et iPhone Duo) image par image, pour la vidéo de lancement (scripts/video-lancement).
    .executableTarget(name: "scenes", dependencies: [.product(name: "PearlCore", package: "PearlCore")],
                      exclude: ["Art/LagoonBackground.swift", "Art/CardStyle.swift", "Art/House3D", "Art/Atelier3D"]),
    // L'huître 3D de l'app (RealityKit) rendue sur le Mac, sans simulateur, pour les images du site (scripts/site/rendus-3d.sh).
    // *.generated.swift : copies des scènes 3D de l'app (huître, écrin) sans leur vue UIKit, refaites par le script.
    .executableTarget(name: "huitre3d", dependencies: [.product(name: "PearlCore", package: "PearlCore")],
                      exclude: ["Art/LagoonBackground.swift", "Art/CardStyle.swift", "Art/Oyster3D", "Art/Ecrin3D", "Art/House3D", "Art/Atelier3D",
                                "Art/PearlPhotos", "Art/JewelPhotos", "Art/FindPhotos", "Art/CreationPhotos", "Art/thief-fish.png"]),
    // La Maison de Rose (RealityKit + décor 2D) rendue sur le Mac, sans simulateur, dans chaque état (scripts/maison/rendus.sh).
    // House3D, Canvas2D.swift, Palette.swift : liens vers ios/PearlInc/Art.
    .executableTarget(name: "maison3d", dependencies: [.product(name: "PearlCore", package: "PearlCore")],
                      exclude: ["House3D/House3DView.swift"]),
    // L'établi de sertissage (RealityKit) et les créations de l'atelier, rendus sur le Mac (scripts/atelier/rendus.sh).
    .executableTarget(name: "atelier3d", dependencies: [.product(name: "PearlCore", package: "PearlCore")],
                      exclude: ["Art/LagoonBackground.swift", "Art/CardStyle.swift", "Art/Oyster3D", "Art/Ecrin3D", "Art/House3D/House3DView.swift", "Art/Atelier3D/Workbench3DView.swift",
                                "Art/PearlPhotos", "Art/JewelPhotos", "Art/FindPhotos", "Art/CreationPhotos", "Art/thief-fish.png"]),
  ])
