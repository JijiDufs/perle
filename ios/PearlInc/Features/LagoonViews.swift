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
                Text(game.lagoon.name).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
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
            .accessibilityHint(open && !here ? Text("Pêcher ici") : Text(verbatim: ""))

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
                Button(oddsShown == lagoon.id ? LocalizedStringKey("Masquer les probabilités") : LocalizedStringKey("Probabilités")) {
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
        let top = Self.wallTop(k, boat: voyage.boat) * h
        let bottom = top + Self.wall * h
        let water = LagoonArt.Style.of(lagoon: voyage.to).water
        let wallRect = CGRect(x: 0, y: top, width: w, height: bottom - top)
        c.fill(Path(wallRect), with: .linearGradient(
            Gradient(colors: [Color(hex: water[1]), Color(hex: water[2]), Color(hex: water[3])]),
            startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: bottom)))
        if voyage.boat {
            var sea = c
            sea.clip(to: Path(wallRect))
            drawCrossing(&sea, w: w, h: h, k: k, t: t, to: water)
        }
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

extension LagoonVoyageView {
    /// Haut du mur (en hauteurs d'écran) : il monte du bas, couvre l'écran autour de la mi-temps, repart en haut.
    /// En barque, il monte vite, reste le temps de la traversée (peinte dessus), puis repart.
    static func wallTop(_ k: Double, boat: Bool) -> Double {
        guard boat else { return 1 - k * (1 + wall) }
        let rise = 0.14, leave = 0.86
        if k < rise { return 1 - k / rise }
        if k < leave { return -(wall - 1) * (k - rise) / (leave - rise) }
        return -(wall - 1) - (k - leave) / (1 - leave)
    }

    /// La première traversée : la barque de Rose file sur la mer, de la Crique (à gauche) vers le nouveau lagon (à droite).
    fileprivate func drawCrossing(_ c: inout GraphicsContext, w: Double, h: Double, k: Double, t: Double, to water: [String]) {
        let home = LagoonArt.Style.lagoon.water
        let horizon = h * 0.42
        c.fill(Path(CGRect(x: 0, y: 0, width: w, height: horizon)), with: .linearGradient(
            Gradient(colors: [Color(hex: "#ffe6c4"), Color(hex: "#cfeef0"), Color(hex: water[0])]),
            startPoint: .zero, endPoint: CGPoint(x: w, y: horizon * 0.6)))
        c.fill(Path(CGRect(x: 0, y: horizon, width: w, height: h - horizon)), with: .linearGradient(
            Gradient(colors: [Color(hex: home[1]), Color(hex: water[1]), Color(hex: water[2])]),
            startPoint: CGPoint(x: 0, y: horizon), endPoint: CGPoint(x: w, y: h)))
        // Les vagues.
        for row in 0..<7 {
            let y = horizon + (h - horizon) * (0.06 + Double(row) * 0.13)
            var wave = Path()
            var x = -10.0
            while x <= w + 10 {
                let p = CGPoint(x: x, y: y + sin(x / (18 + Double(row) * 6) + t * 1.4 + Double(row)) * (1.5 + Double(row) * 0.6))
                if x == -10 { wave.move(to: p) } else { wave.addLine(to: p) }
                x += 8
            }
            c.stroke(wave, with: .color(.white.opacity(0.18)), lineWidth: 1.2)
        }
        // Deux mouettes.
        for i in 0..<2 {
            let gx = (w * (0.15 + 0.45 * Double(i)) + t * 22).truncatingRemainder(dividingBy: w + 40) - 20
            let gy = horizon * (0.35 + 0.2 * Double(i)) + sin(t * 1.3 + Double(i)) * 4
            let flap = 4 + sin(t * 6 + Double(i)) * 3
            var gull = Path()
            gull.move(to: CGPoint(x: gx - 9, y: gy))
            gull.addQuadCurve(to: CGPoint(x: gx, y: gy), control: CGPoint(x: gx - 5, y: gy - flap))
            gull.addQuadCurve(to: CGPoint(x: gx + 9, y: gy), control: CGPoint(x: gx + 5, y: gy - flap))
            c.stroke(gull, with: .color(Color(hex: "#3a4a52").opacity(0.8)), lineWidth: 1.5)
        }
        // La barque : elle entre à gauche, ralentit et s'arrête un peu après le milieu (on plonge ensuite).
        let p = min(1, max(0, (k - 0.1) / 0.62))
        let eased = 1 - pow(1 - p, 3)
        let scale = w / 390
        let bx = -0.2 * w + eased * 0.78 * w
        let by = horizon + (h - horizon) * 0.38 + sin(t * 2) * 3 * scale
        var wake = Path()
        for i in 1...4 {
            let d = Double(i) * 22 * scale
            wake.move(to: CGPoint(x: bx - 30 * scale - d, y: by + 10 * scale - Double(i) * 2))
            wake.addLine(to: CGPoint(x: bx - 30 * scale - d - 16 * scale, y: by + 10 * scale + Double(i) * 2))
        }
        c.stroke(wake, with: .color(.white.opacity(0.45 * p)), lineWidth: 1.5)
        var boat = c
        boat.translateBy(x: bx, y: by)
        boat.rotate(by: .radians(sin(t * 1.7) * 0.06))
        boat.scaleBy(x: scale, y: scale)
        var hull = Path()
        hull.move(to: CGPoint(x: -44, y: 0))
        hull.addLine(to: CGPoint(x: 46, y: -2))
        hull.addQuadCurve(to: CGPoint(x: 30, y: 16), control: CGPoint(x: 42, y: 12))
        hull.addLine(to: CGPoint(x: -30, y: 16))
        hull.addQuadCurve(to: CGPoint(x: -44, y: 0), control: CGPoint(x: -42, y: 10))
        hull.closeSubpath()
        boat.fill(hull, with: .color(Color(hex: "#8a5a3a")))
        boat.stroke(Path { $0.move(to: CGPoint(x: -42, y: 4)); $0.addLine(to: CGPoint(x: 44, y: 2)) }, with: .color(Color(hex: "#f1dcc0")), lineWidth: 2)
        boat.stroke(Path { $0.move(to: CGPoint(x: 0, y: 0)); $0.addLine(to: CGPoint(x: 0, y: -74)) }, with: .color(Color(hex: "#5a3a2a")), lineWidth: 3)
        var sail = Path()
        sail.move(to: CGPoint(x: 3, y: -70))
        sail.addQuadCurve(to: CGPoint(x: 3, y: -8), control: CGPoint(x: 14, y: -40))
        sail.addLine(to: CGPoint(x: 50, y: -10))
        sail.closeSubpath()
        boat.fill(sail, with: .color(Color(hex: "#f6ecd6")))
        var flag = Path()
        flag.move(to: CGPoint(x: 0, y: -74))
        flag.addLine(to: CGPoint(x: -14, y: -70 + sin(t * 5) * 2))
        flag.addLine(to: CGPoint(x: 0, y: -66))
        boat.fill(flag, with: .color(Color(hex: "#e07a8a")))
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

extension PearlCore.Lagoon {
    /// Le voleur du lagon est la pieuvre (le Jardin d'algues) : ses textes au féminin.
    var octopus: Bool { thief == "octopus" }
}
