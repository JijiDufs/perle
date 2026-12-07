import SwiftUI
import PearlCore

/// En haut de la Pêche : le nom du lagon, qui ouvre la feuille des lagons (docs/lagons.md §4).
struct LagoonChip: View {
    @Environment(GameModel.self) private var game
    @Binding var showLagoons: Bool

    var body: some View {
        Button { showLagoons = true } label: {
            HStack(spacing: 6) {
                Image(systemName: "map.fill").font(.caption)
                Text(game.lagoon.name).font(.subheadline.weight(.semibold))
                Image(systemName: "chevron.down").font(.caption2.weight(.bold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .glass(Capsule())
        }
        .disabled(!game.canTravel)
        .opacity(game.canTravel ? 1 : 0.55)
        .accessibilityLabel("Lagon : \(game.lagoon.name)")
        .accessibilityHint("Ouvre la liste des lagons pour changer d’endroit.")
    }
}

/// La feuille des lagons : une carte par lagon de la version (Apple 2.1 : rien d'« à venir »), verrouillée avec son niveau.
struct LagoonSheet: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismiss
    /// Le lagon choisi : le voyage part quand la feuille est refermée, pour qu'on voie les bulles monter.
    var choose: (String) -> Void
    @State private var oddsShown: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(game.catalog.lagoons) { lagoon in card(lagoon) }
                    Text("Même huître et mêmes chances dans tous les lagons : seules les perles et les trouvailles changent. Chaque lagon garde son huître posée, et la garantie compte les huîtres ouvertes partout.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
            }
            .navigationTitle("Lagons")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fermer") { dismiss() } } }
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
    }

    private func card(_ lagoon: PearlCore.Lagoon) -> some View {
        let open = game.player.isLagoonOpen(lagoon.id, catalog: game.catalog)
        let here = lagoon.id == game.player.lagoon
        let found = lagoon.pearls.filter { game.player.count(of: $0) > 0 }.count
        return VStack(alignment: .leading, spacing: 12) {
            Button {
                guard open, !here else { return }
                choose(lagoon.id)
                dismiss()
            } label: {
                ZStack(alignment: .bottomLeading) {
                    LagoonThumbnail(lagoon: lagoon.id)
                        .frame(height: 110)
                        .saturation(open ? 1 : 0.2)
                    LinearGradient(colors: [.clear, .black.opacity(0.45)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(lagoon.name).font(.title3.weight(.bold))
                            Spacer()
                            if here {
                                Text("Tu pêches ici").font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 4).glass(Capsule())
                            } else if !open {
                                Label("Niveau \(lagoon.level)", systemImage: "lock.fill").font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 4).glass(Capsule())
                            } else {
                                Image(systemName: "arrow.right.circle.fill").font(.title2)
                            }
                        }
                        Text(lagoon.description).font(.footnote).opacity(0.85).multilineTextAlignment(.leading)
                    }
                    .foregroundStyle(.white)
                    .padding(12)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .disabled(!open || !game.canTravel)  // le lagon où l'on est : le toucher ne fait rien, mais il reste en pleine lumière
            .accessibilityElement(children: .combine)
            .accessibilityHint(open && !here ? "Pêcher ici" : "")

            // La série : les 7 perles, en silhouette tant qu'on ne les a pas.
            HStack(spacing: 0) {
                ForEach(lagoon.pearls, id: \.self) { id in
                    let pearl = game.catalog.pearl(id)
                    let owned = game.player.count(of: id) > 0
                    PearlThumb(look: PearlLook(pearl, traits: nil, catalog: game.catalog), glow: owned ? pearl.glow : nil, size: 15)
                        .colorMultiply(owned ? .white : .black)
                        .opacity(owned ? 1 : 0.45)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Série : \(found) perles sur \(lagoon.pearls.count)")
            HStack {
                Text("Série · \(found) / \(lagoon.pearls.count)").font(.subheadline.weight(.semibold).monospacedDigit())
                Spacer()
                Button(oddsShown == lagoon.id ? "Masquer les probabilités" : "Probabilités") {
                    withAnimation(.snappy) { oddsShown = oddsShown == lagoon.id ? nil : lagoon.id }
                }
                .font(.subheadline)
            }
            if oddsShown == lagoon.id { OddsList(lagoon: lagoon) }
        }
        .padding(14)
        .glassPanel(cornerRadius: 22, shade: 0.2)
    }
}

/// Le décor d'un lagon, immobile, en vignette.
struct LagoonThumbnail: View {
    let lagoon: String

    var body: some View {
        Canvas { c, size in
            let art = LagoonArt(time: 0, focus: .init(x: Double(size.width) / 2, y: Double(size.height) * 0.75, size: Double(size.height) * 0.6),
                                shadow: false, style: .of(lagoon: lagoon))
            art.draw(&c, size: size)
        }
        .accessibilityHidden(true)
    }
}

/// Le passage d'un lagon à l'autre : un mur de bulles monte du bas et couvre l'écran ; le nouveau lagon et son huître
/// sont derrière quand il repart vers le haut. « Réduire les animations » : le même mur, sans bulles, qui glisse.
struct LagoonVoyageView: View {
    let voyage: GameModel.Voyage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Hauteur du mur de bulles, en hauteurs d'écran : il couvre tout l'écran autour de la mi-temps.
    private static let wall = 1.3

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { c, size in
                let k = min(1, max(0, timeline.date.timeIntervalSince(voyage.startedAt) * 1000 / voyage.ms))
                draw(&c, size: size, k: k, t: timeline.date.timeIntervalSinceReferenceDate)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(_ c: inout GraphicsContext, size: CGSize, k: Double, t: Double) {
        let w = Double(size.width), h = Double(size.height)
        // Le mur monte : tout en bas à k = 0, tout en haut à k = 1, l'écran entièrement couvert autour de k = 0,5.
        let top = h - k * (1 + Self.wall) * h
        let bottom = top + Self.wall * h
        let water = LagoonArt.Style.of(lagoon: voyage.to).water
        c.fill(Path(CGRect(x: 0, y: top, width: w, height: bottom - top)), with: .linearGradient(
            Gradient(colors: [Color(hex: water[1]), Color(hex: water[2]), Color(hex: water[3])]),
            startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: bottom)))
        if reduceMotion { return }
        var rand = SplitMix(seed: 7)
        for i in 0..<90 {
            // Les bulles se pressent aux bords du mur (en haut surtout), quelques-unes dedans.
            let edge = i % 3
            let along = rand.next()
            let y: Double = switch edge {
            case 0: top - h * 0.12 * rand.next()
            case 1: top + h * 0.1 * rand.next()
            default: bottom - h * 0.06 + h * 0.1 * rand.next()
            }
            let r = w * (0.025 + 0.09 * rand.next())
            let phase = rand.next() * 6.28
            let x = along * w + sin(t * 3 + phase) * 6
            let wobbleY = y - sin(t * 2 + phase) * 4
            let disc = Path(ellipseIn: CGRect(x: x - r, y: wobbleY - r, width: r * 2, height: r * 2))
            c.fill(disc, with: .radialGradient(Gradient(colors: [Color(hex: water[0]).opacity(0.35), Color(hex: water[1]).opacity(0.85)]),
                                                center: CGPoint(x: x - r * 0.3, y: wobbleY - r * 0.3), startRadius: 0, endRadius: r * 1.2))
            c.stroke(disc, with: .color(.white.opacity(0.55)), lineWidth: max(1, r * 0.06))
            c.fill(Path(ellipseIn: CGRect(x: x - r * 0.55, y: wobbleY - r * 0.6, width: r * 0.38, height: r * 0.26)),
                   with: .color(.white.opacity(0.8)))
        }
    }
}

/// Petit générateur à graine : les bulles sont les mêmes à chaque image.
private struct SplitMix {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> Double {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return Double((z ^ (z >> 31)) >> 11) / Double(1 << 53)
    }
}
