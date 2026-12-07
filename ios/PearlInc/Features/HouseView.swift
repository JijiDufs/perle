import PearlCore
import SwiftUI

/// L'onglet Maison : la Maison de Rose en coupe, au bout du ponton. Toucher une pièce s'en approche ; glisser le doigt
/// fait tourner la Maison. En bas, les lettres de Rose : lire une lettre restaure un élément (le Core décide, la vue
/// montre). Sur le Duo ouvert, la Maison à gauche du pli, les lettres à droite.
struct HouseView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    typealias Room = House3DScene.Kind

    @State private var focus: Room?
    @State private var yaw = 0.0
    @State private var dragStartYaw: Double?
    @State private var letter: Chapter?
    /// Après la lecture : on s'approche de la pièce que la lettre a rallumée.
    @State private var restoredRoom: Room?
    @State private var atelier = false

    /// Le joueur tourne la Maison, sans passer derrière.
    private static let maxYaw = 32.0

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            // Lettres et en-tête dans la zone sûre (au-dessus des onglets) ; la Maison dessous, sur tout l'écran.
            VStack(spacing: 10) {
                header
                Spacer(minLength: 0)
                panel
                    // Duo ouvert : toute la colonne à côté du pli, ou la moitié sous un pli horizontal ; sinon sous la Maison.
                    .frame(maxHeight: size.height * (game.foldX != nil ? 0.8 : game.foldY != nil ? 0.5 : 0.36))
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .padding(.top, game.foldY.map { max(0, $0 - proxy.frame(in: .global).minY) } ?? 0)
            .besideFold(game.foldX)
            .frame(width: size.width, height: size.height)
            .background {
                House3DView(look: game.houseLook, yaw: yaw, focus: focus, area: houseArea(size, proxy.safeAreaInsets),
                            animated: !reduceMotion) { room in
                    select(room)
                }
                .simultaneousGesture(rotation)
                .accessibilityHidden(true)
            }
        }
        .foregroundStyle(.white)
        .background(Palette.night.ignoresSafeArea())
        .animation(reduceMotion ? nil : .snappy, value: focus)
        .sheet(item: $letter, onDismiss: {
            if let restoredRoom { select(restoredRoom) }
            restoredRoom = nil
        }) { chapter in
            // Le jeu est repassé à la main : lancée sur le Mac (scripts/mac-run.sh), l'app ne le transmet pas aux panneaux.
            LetterView(chapter: chapter) { restoredRoom = House3DScene.room(for: chapter.restores) }.environment(game)
        }
        // L'atelier monte depuis le bas, par-dessus la Maison.
        .fullScreenCover(isPresented: $atelier) { AtelierView().environment(game) }
        // VoiceOver : la Maison dessinée est cachée ; ses pièces s'ouvrent par des actions.
        .accessibilityElement(children: .contain)
        .accessibilityActions {
            ForEach(rooms, id: \.self) { room in
                Button { select(room) } label: { Text("S’approcher : \(name(of: room))") }
            }
        }
        .onChange(of: game.tab) { _, tab in if tab != .house { focus = nil } }
    }

    // MARK: - Mise en page

    /// Où poser la Maison : au-dessus des lettres ; sur le Duo ouvert, du côté du pli sans texte.
    /// `size` : la zone sûre ; le rectangle rendu est dans l'écran entier (la Maison passe sous les barres).
    private func houseArea(_ size: CGSize, _ insets: EdgeInsets) -> CGRect {
        if let fold = game.foldX {
            return CGRect(x: 8, y: insets.top + size.height * 0.1, width: max(80, fold - 24), height: size.height * 0.8)
        }
        if let fold = game.foldY { return CGRect(x: 0, y: 8, width: size.width + insets.leading + insets.trailing, height: max(80, fold - 24)) }
        return CGRect(x: 0, y: insets.top + size.height * 0.07, width: size.width + insets.leading + insets.trailing,
                      height: size.height * 0.55)
    }

    private var rooms: [Room] { House3DScene.plan(game.houseStage).rooms.map(\.kind) }

    private var rotation: some Gesture {
        DragGesture(minimumDistance: 14)
            .onChanged { drag in
                let start = dragStartYaw ?? yaw
                dragStartYaw = start
                yaw = min(Self.maxYaw, max(-Self.maxYaw, start + drag.translation.width * 0.18))
            }
            .onEnded { _ in dragStartYaw = nil }
    }

    private func select(_ room: Room?) {
        guard room != focus else { return }
        game.audio.tap()
        focus = room.flatMap { rooms.contains($0) ? $0 : nil }
    }

    // MARK: - En-tête

    private var header: some View {
        // Le retour au-dessus du titre : le titre garde toute la largeur (colonne du Duo, grand texte).
        VStack(alignment: .leading, spacing: 10) {
            if focus != nil {
                Button { select(nil) } label: { Label("La Maison", systemImage: "chevron.left") }
                    .buttonStyle(GlassButtonStyle(compact: true))
                    .fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(focus.map(name(of:)) ?? stageName).font(.title2.weight(.bold))
                Text(game.catalog.rank(forLevel: game.levelProgress.level).title)
                    .font(.subheadline)
                    .opacity(0.75)
            }
            .shadow(color: .black.opacity(0.5), radius: 6)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Le nom de la Maison selon le rang (cahier §8), de la cabane à la haute joaillerie.
    private var stageName: String {
        switch game.houseStage {
        case 0: String(localized: "La cabane du ponton")
        case 1: String(localized: "La maison du perlier")
        case 2: String(localized: "La petite boutique")
        case 3: String(localized: "Pearl Inc.")
        case 4: String(localized: "Pearl Inc., la maison des maîtres")
        default: String(localized: "Pearl Inc., haute joaillerie")
        }
    }

    private func name(of room: Room) -> String {
        switch room {
        case .boutique: String(localized: "La boutique")
        case .atelier: String(localized: "L’établi")
        case .bureau: String(localized: "Le bureau de Rose")
        case .grenier: String(localized: "Le grenier")
        case .salon: String(localized: "Le salon Pearl Inc.")
        case .musee: String(localized: "L’aile du musée")
        }
    }

    // MARK: - Les lettres

    /// Le panneau épouse son contenu ; il ne défile que s'il dépasse la hauteur permise (grand texte, beaucoup de lettres).
    private var panel: some View {
        ViewThatFits(in: .vertical) {
            panelContent
            ScrollView { panelContent }
        }
        .glassPanel(cornerRadius: 24, shade: 0.35)
    }

    private var panelContent: some View {
            VStack(alignment: .leading, spacing: 10) {
                if let focus {
                    roomPanel(focus)
                } else {
                    Text("Les lettres de Rose").font(.headline)
                    letterRows(game.availableLetters)
                    footer
                    if game.atelierOpen { atelierButton }
                    Text("Touche une pièce pour t’en approcher, glisse le doigt pour tourner la Maison.")
                        .font(.footnote)
                        .opacity(0.7)
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
    }

    @ViewBuilder private var footer: some View {
        if let next = game.nextLetter {
            Label { Text("Prochaine lettre au niveau \(next.level)") } icon: { Image(systemName: "envelope") }
                .font(.subheadline)
                .opacity(0.8)
        }
    }

    @ViewBuilder
    private func roomPanel(_ room: Room) -> some View {
        let letters = game.catalog.chapters.filter { House3DScene.room(for: $0.restores) == room }
        let arrived = game.availableLetters.filter { House3DScene.room(for: $0.restores) == room }
        if letters.isEmpty {
            Text(room == .salon ? "Le salon où Pearl Inc. reçoit ses clients." : "Les plus belles pièces de la Maison, sous verre.")
                .font(.subheadline)
        } else if arrived.contains(where: { !game.isRead($0) }) || arrived.isEmpty {
            Text("La pièce dort sous les draps. Une lettre de Rose la réveillera.").font(.subheadline)
        } else {
            Text("Rallumée par les lettres de Rose.").font(.subheadline)
        }
        if room == .atelier, game.atelierOpen { atelierButton }
        letterRows(arrived)
        if let next = letters.first(where: { chapter in !arrived.contains { $0.id == chapter.id } }) {
            Label { Text("Prochaine lettre pour cette pièce au niveau \(next.level)") } icon: { Image(systemName: "envelope") }
                .font(.subheadline)
                .opacity(0.8)
        }
    }

    /// L'atelier n'existe qu'une fois la lettre de l'établi lue : avant, aucun bouton.
    private var atelierButton: some View {
        Button {
            game.audio.tap()
            atelier = true
        } label: { Label("Entrer dans l’atelier", systemImage: "hammer") }
            .buttonStyle(PearlButtonStyle(compact: true))
    }

    private func letterRows(_ letters: [Chapter]) -> some View {
        // Les lettres à lire d'abord.
        let sorted = letters.filter { !game.isRead($0) } + letters.filter { game.isRead($0) }
        return ForEach(sorted) { chapter in
            Button { letter = chapter } label: {
                HStack(spacing: 12) {
                    Image(systemName: game.isRead(chapter) ? "envelope.open" : "envelope.fill")
                        .foregroundStyle(game.isRead(chapter) ? .white.opacity(0.7) : Palette.gold)
                        .font(.title3)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(chapter.title).font(.body.weight(.semibold)).multilineTextAlignment(.leading)
                        Text(game.isRead(chapter) ? chapter.restoresLabel : String(localized: "À lire"))
                            .font(.footnote)
                            .opacity(0.75)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote).opacity(0.5)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.vertical, 4)
            .accessibilityHint(game.isRead(chapter) ? Text("Relire la lettre") : Text("Lire la lettre de Rose"))
        }
    }
}

/// Une lettre de Rose, sur papier. L'ouvrir pour la première fois la lit : l'élément est restauré, la récompense donnée.
private struct LetterView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let chapter: Chapter
    /// Appelé quand la lettre vient d'être lue pour la première fois.
    var onRestored: () -> Void

    @State private var gainedDust: Int?

    private static let paper = Color(hex: "#F6EEDC"), ink = Color(hex: "#3A2A22")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Lettre \(chapter.number)")
                        .font(.caption.weight(.bold))
                        .tracking(2)
                        .textCase(.uppercase)
                        .foregroundStyle(Self.ink.opacity(0.6))
                    Text(chapter.title)
                        .font(.system(.title2, design: .serif).weight(.semibold))
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(chapter.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph)
                            .font(.system(.body, design: .serif))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text("Rose")
                        .font(.system(.title3, design: .serif).italic())
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    if let gainedDust {
                        VStack(alignment: .leading, spacing: 6) {
                            Label { Text("Restauré : \(chapter.restoresLabel)") } icon: { Image(systemName: "sparkles") }
                            Text("+ \(gainedDust) ✦ · + \(game.tuning.chapterRewardReputation) de réputation")
                                .font(.subheadline.monospacedDigit())
                        }
                        .font(.subheadline.weight(.semibold))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Self.ink.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    // La lettre de la barque : on peut partir tout de suite vers le lagon qu'elle montre.
                    if chapter.restores == .boat, let lagoon = game.lagoonToDiscover {
                        Button {
                            dismiss()
                            game.sail(to: lagoon.id, reduceMotion: reduceMotion)
                        } label: {
                            Label("Prendre la barque : \(lagoon.name)", systemImage: "sailboat.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .foregroundStyle(Self.paper)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Self.ink)
                    }
                }
                .foregroundStyle(Self.ink)
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .background(Self.paper.ignoresSafeArea())
            .toolbar { Button("Fermer") { dismiss() } }
            .toolbarColorScheme(.light, for: .navigationBar)
        }
        .presentationDetents([.large])
        .onAppear {
            guard gainedDust == nil, !game.isRead(chapter), let dust = game.readLetter(chapter.id) else { return }
            gainedDust = dust
            onRestored()
        }
    }
}
