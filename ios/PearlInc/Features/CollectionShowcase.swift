import SwiftUI
import UIKit.UIGestureRecognizerSubclass
import PearlCore

/// Les deux affichages des cartes de la collection ; le choix est gardé sur le téléphone.
enum CollectionLayout: String { case showcase, list }

/// Dimensions du présentoir et taille des pages : de l'affichage seulement, aucune règle de jeu.
enum Showcase {
    /// Rangées de compartiments par page : une page = colonnes × rangées (4 × 5 = 20 sur iPhone).
    static let rows = 5
    /// Lignes par page dans la liste.
    static let listPageSize = 10
    /// Largeur minimale d'un compartiment ; le nombre de colonnes en découle (toujours pair, pour le pli du Duo).
    static let wellMinWidth: CGFloat = 72
    /// Très grand texte : compartiments deux fois plus larges, donc moins de colonnes.
    static let largeTextScale: CGFloat = 2
    static let wellHeight: CGFloat = 88
    static let wellSpacing: CGFloat = 8
    static let wellRadius: CGFloat = 14
    /// Écran intérieur du Duo : la gouttière du milieu, sur le pli.
    static let foldGutter: CGFloat = 30
    static let trayPadding: CGFloat = 12
    static let trayRadius: CGFloat = 22
    /// La page qui part glisse de sa largeur plus cet écart : elle sort de l'écran.
    static let pageSpacing: CGFloat = 32
    /// Distance de doigt, à l'horizontale, pour tourner la page.
    static let swipeDistance: CGFloat = 30
    /// Le doigt doit partir dans ce délai (secondes) : au-delà, c'est un appui long.
    static let swipeStartDelay = 0.2
    /// … ou vitesse de départ d'un geste vif (points par seconde).
    static let flickSpeed: CGFloat = 300
    static let thumbHeight: CGFloat = 56
    static let pearlSize: CGFloat = 24
    static let giantPearlSize: CGFloat = 29
    static let jewelSize: CGFloat = 56
    /// Velours du plateau : bleu nuit pour les perles (l'intérieur des écrins), bordeaux pour les bijoux (le salon).
    static let pearlVelvet = [Color(hex: "#2A3152"), Color(hex: "#10131F")]
    static let jewelVelvet = [Color(hex: "#4A1426"), Color(hex: "#1C060D")]
    /// Vert sombre, comme le velours de l'établi, pour les créations.
    static let creationVelvet = [Color(hex: "#1D4034"), Color(hex: "#08160F")]
}

/// Les cartes d'un volet, page par page (glisser, ou les flèches) : un plateau de joaillier à compartiments,
/// ou la liste. Seule la page affichée est dessinée. Changer son `id` revient à la première page.
struct CardPages<Card: Identifiable, Well: View, Row: View>: View {
    @Environment(GameModel.self) private var game
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let cards: [Card]
    let layout: CollectionLayout
    let velvet: [Color]
    @ViewBuilder let well: (Card) -> Well
    @ViewBuilder let row: (Card) -> Row
    @State private var page = 0
    @State private var direction = PageDirection()
    @State private var width: CGFloat = 0

    var body: some View {
        let columns = columnCount
        let size = layout == .showcase ? columns * Showcase.rows : Showcase.listPageSize
        let pageCount = max(1, (cards.count + size - 1) / size)
        let current = min(page, pageCount - 1)
        let shown = Array(cards.dropFirst(current * size).prefix(size))
        VStack(spacing: 12) {
            Group {
                if layout == .showcase {
                    // Plusieurs pages : un plateau toujours plein (cases vides), les flèches ne bougent pas.
                    tray(shown, columns: columns, slots: pageCount > 1 ? size : (shown.count + columns - 1) / columns * columns)
                } else {
                    GlassList { ForEach(shown) { row($0) } }
                }
            }
            .id(current)
            .transition(reduceMotion ? AnyTransition.identity : AnyTransition(PageSlide(direction: direction)))
            .gesture(HorizontalSwipe { forward in go(current + (forward ? 1 : -1), from: current, of: pageCount) })
            .accessibilityScrollAction { edge in
                if edge == .trailing { go(current + 1, from: current, of: pageCount) }
                if edge == .leading { go(current - 1, from: current, of: pageCount) }
            }
            if pageCount > 1 { pager(current, pageCount) }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    private func go(_ target: Int, from current: Int, of pageCount: Int) {
        guard (0..<pageCount).contains(target) else { return }
        game.audio.tap()
        direction.forward = target > current
        withAnimation(reduceMotion ? nil : .snappy) { page = target }
        AccessibilityNotification.Announcement(String(localized: "Page \(target + 1) sur \(pageCount)")).post()
    }

    /// Nombre pair de colonnes selon la largeur : le pli du Duo tombe dans la gouttière du milieu.
    private var columnCount: Int {
        guard width > 0 else { return 4 }
        let minWidth = Showcase.wellMinWidth * (typeSize.isAccessibilitySize ? Showcase.largeTextScale : 1)
        let inner = width - 2 * Showcase.trayPadding - (game.foldX == nil ? 0 : Showcase.foldGutter - Showcase.wellSpacing)
        return max(2, Int((inner + Showcase.wellSpacing) / (minWidth + Showcase.wellSpacing)) / 2 * 2)
    }

    private func tray(_ shown: [Card], columns: Int, slots: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: Showcase.trayRadius, style: .continuous)
        let items = (0..<columns).map { GridItem(.flexible(), spacing: game.foldX != nil && $0 == columns / 2 - 1 ? Showcase.foldGutter : Showcase.wellSpacing) }
        return LazyVGrid(columns: items, spacing: Showcase.wellSpacing) {
            ForEach(shown) { well($0) }
            ForEach(shown.count..<max(shown.count, slots), id: \.self) { _ in ShowcaseWell { Color.clear }.opacity(0.55).accessibilityHidden(true) }
        }
        .padding(Showcase.trayPadding)
        .background(shape.fill(LinearGradient(colors: velvet, startPoint: .top, endPoint: .bottom)))
        // Le reflet du velours sous la lampe, puis le filet d'or du plateau.
        .overlay { RadialGradient(colors: [.white.opacity(0.1), .clear], center: .top, startRadius: 0, endRadius: 260).clipShape(shape).allowsHitTesting(false) }
        .overlay(shape.strokeBorder(LinearGradient(colors: [Palette.gold, Palette.gold.opacity(0.45)], startPoint: .top, endPoint: .bottom), lineWidth: 1.5))
        .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
    }

    @ViewBuilder
    private func pager(_ current: Int, _ pageCount: Int) -> some View {
        let label = Text("Page \(current + 1) / \(pageCount)")
            .font(.subheadline.weight(.semibold).monospacedDigit())
            .foregroundStyle(.white)
            .accessibilityLabel("Page \(current + 1) sur \(pageCount)")
        let previous = pageButton("chevron.left", "Page précédente", to: current - 1, from: current, of: pageCount)
        let next = pageButton("chevron.right", "Page suivante", to: current + 1, from: current, of: pageCount)
        if game.foldX == nil {
            HStack(spacing: 18) { previous; label; next }
        } else {
            // Duo ouvert : rien sur le pli, le numéro à gauche et les flèches à droite.
            HStack(spacing: Showcase.foldGutter) {
                label.frame(maxWidth: .infinity)
                HStack(spacing: 18) { previous; next }.frame(maxWidth: .infinity)
            }
        }
    }

    private func pageButton(_ symbol: String, _ label: LocalizedStringKey, to target: Int, from current: Int, of pageCount: Int) -> some View {
        let enabled = (0..<pageCount).contains(target)
        return Button {
            go(target, from: current, of: pageCount)
        } label: {
            Image(systemName: symbol).font(.headline).foregroundStyle(.white).frame(width: 44, height: 44).glass(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }
}

/// Glisser à l'horizontale tourne la page. Un geste UIKit, qui refuse de commencer si le doigt part à la verticale :
/// un `DragGesture` posé ici bloquait le défilement de l'écran.
private struct HorizontalSwipe: UIGestureRecognizerRepresentable {
    let onSwipe: (_ forward: Bool) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> HorizontalPan {
        let pan = HorizontalPan()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: HorizontalPan, context: Context) {
        guard pan.state == .ended else { return }
        let move = pan.translation(in: pan.view), startSpeed = context.coordinator.startSpeed
        if abs(move.x) >= Showcase.swipeDistance, abs(move.x) > abs(move.y) {
            onSwipe(move.x < 0)
        } else if abs(move.y) < Showcase.swipeDistance, abs(startSpeed) >= Showcase.flickSpeed {
            // Geste vif : le doigt est déjà levé quand le geste est reconnu, il ne reste que sa vitesse de départ.
            onSwipe(startSpeed < 0)
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var startSpeed: CGFloat = 0

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            let speed = pan.velocity(in: pan.view)
            startSpeed = speed.x
            return abs(speed.x) > abs(speed.y)
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }
}

/// Le glissement abandonne si le doigt ne part pas tout de suite : sinon, tant qu'il attend, l'appui long n'ouvre pas son menu.
final class HorizontalPan: UIPanGestureRecognizer {
    private var giveUp: DispatchWorkItem?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        let item = DispatchWorkItem { [weak self] in if self?.state == .possible { self?.state = .failed } }
        giveUp = item
        DispatchQueue.main.asyncAfter(deadline: .now() + Showcase.swipeStartDelay, execute: item)
    }

    override func reset() {
        giveUp?.cancel()
        giveUp = nil
        super.reset()
    }
}

/// Le sens où l'on tourne la page, lu quand la transition joue : la page qui part doit le connaître aussi.
@MainActor private final class PageDirection { var forward = true }

/// La page suivante arrive par la droite et l'ancienne part à gauche ; l'inverse en revenant.
private struct PageSlide: Transition {
    let direction: PageDirection

    func body(content: Content, phase: TransitionPhase) -> some View {
        let side: CGFloat = phase.isIdentity ? 0 : (phase == .willAppear) == direction.forward ? 1 : -1
        content.visualEffect { view, proxy in view.offset(x: side * (proxy.size.width + Showcase.pageSpacing)) }
    }
}

/// Un compartiment du plateau : un creux dans le velours.
struct ShowcaseWell<Content: View>: View {
    @ScaledMetric(relativeTo: .caption) private var height = Showcase.wellHeight
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Showcase.wellRadius, style: .continuous)
        content
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(shape.fill(Color.black.opacity(0.32).shadow(.inner(color: .black.opacity(0.7), radius: 4, y: 2))))
            .overlay(shape.strokeBorder(.white.opacity(0.08), lineWidth: 1))
            .contentShape(shape)
    }
}

/// Une perle posée dans son compartiment : sa photo (forme, reflet, fêlure), son lustre, sa valeur, son cœur de favori.
struct PearlWell: View {
    @Environment(GameModel.self) private var game
    let card: PearlCard
    let open: () -> Void

    var body: some View {
        let pearl = game.catalog.pearl(card.pearlId)
        Button(action: open) {
            ShowcaseWell {
                VStack(spacing: 2) {
                    PearlThumb(look: PearlLook(pearl, traits: card.traits, catalog: game.catalog), glow: pearl.glow,
                               size: pearl.id == "giant" ? Showcase.giantPearlSize : Showcase.pearlSize, cracked: card.cracked)
                        .frame(height: Showcase.thumbHeight)
                    WellValue(text: "\(Int(card.value))")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) {
                    Text(verbatim: card.lustre.rawValue).font(.caption2.weight(.bold)).foregroundStyle(.white.opacity(0.75)).padding(7)
                }
                .overlay(alignment: .topTrailing) {
                    if card.favorite == true { Image(systemName: "heart.fill").font(.caption2).foregroundStyle(Palette.gold).padding(7) }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label(pearl))
        }
        .buttonStyle(.plain)
        .contextMenu { pearlMenu(card, game) }
    }

    private func label(_ pearl: PearlType) -> String {
        let lustre = card.lustre.rawValue, value = "\(Int(card.value))"
        return [GameText.pearlName(pearl.name, cracked: card.cracked), String(localized: "lustre \(lustre)"), String(localized: "valeur \(value)"),
                card.favorite == true ? String(localized: "Favori") : nil].compactMap { $0 }.joined(separator: ", ")
    }
}

/// Un bijou posé dans son compartiment : son dessin, une étincelle s'il a l'éclat parfait, sa valeur.
struct JewelWell: View {
    @Environment(GameModel.self) private var game
    let card: JewelCard
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            ShowcaseWell {
                VStack(spacing: 2) {
                    JewelThumb(card: card, size: Showcase.jewelSize)
                    WellValue(text: GameText.jewelValue(card.value))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) {
                    if card.perfect { Image(systemName: "sparkle").font(.caption2.weight(.bold)).foregroundStyle(Palette.gold).padding(7) }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
        }
        .buttonStyle(.plain)
        .contextMenu { jewelMenu(card, game) }
    }

    private var label: String {
        let value = GameText.jewelValue(card.value)
        return [game.catalog.jewelName(card.jewel, variant: card.variant), game.catalog.jewelRarity(card.jewel.rarityId).rarity,
                card.perfect ? String(localized: "Éclat parfait") : nil, String(localized: "valeur \(value)")].compactMap { $0 }.joined(separator: ", ")
    }
}

/// Une création posée dans son compartiment : sa photo, ses étoiles, sa valeur ; un sceau si elle est en vitrine.
struct CreationWell: View {
    @Environment(GameModel.self) private var game
    let card: CraftedCard
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            ShowcaseWell {
                VStack(spacing: 2) {
                    CreationThumb(look: CreationArt.Look(card, catalog: game.catalog), size: Showcase.jewelSize, plain: true)
                    WellValue(text: "\(Int(card.value))")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) {
                    Text(verbatim: "\(card.stars)★").font(.caption2.weight(.bold)).foregroundStyle(Palette.gold).padding(7)
                }
                .overlay(alignment: .topTrailing) {
                    if game.showcasedCreation?.serial == card.serial { Image(systemName: "checkmark.seal.fill").font(.caption2).foregroundStyle(Palette.gold).padding(7) }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(creationLabel(card, game))
        }
        .buttonStyle(.plain)
        .contextMenu { creationMenu(card, game) }
    }
}

/// Ce que VoiceOver dit d'une création : son nom, ses étoiles, sa valeur, la vitrine.
@MainActor func creationLabel(_ card: CraftedCard, _ game: GameModel) -> String {
    let value = "\(Int(card.value))", stars = card.stars
    return [game.catalog.recipe(card.recipeId)?.name ?? card.recipeId, String(localized: "\(stars) étoiles sur 5"), String(localized: "valeur \(value)"),
            game.showcasedCreation?.serial == card.serial ? String(localized: "En vitrine") : nil].compactMap { $0 }.joined(separator: ", ")
}

/// L'appui long sur une création : la mettre dans la vitrine de la Maison, ou l'en retirer. Une création ne se revend pas.
@MainActor @ViewBuilder
func creationMenu(_ card: CraftedCard, _ game: GameModel) -> some View {
    if game.showcasedCreation?.serial == card.serial {
        Button("Retirer de la vitrine", systemImage: "storefront") { game.showcase(creation: nil) }
    } else {
        Button("Mettre en vitrine", systemImage: "storefront") { game.showcase(creation: card.serial) }
    }
    Text("Faite main : elle ne se revend pas.")
}

private struct WellValue: View {
    let text: String

    var body: some View {
        Text(verbatim: text).font(.caption.weight(.semibold).monospacedDigit()).foregroundStyle(Palette.gold)
            .lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 4)
    }
}

/// L'appui long sur une perle (ligne ou compartiment) : favori, revente, ou pourquoi on la garde.
@MainActor @ViewBuilder
func pearlMenu(_ card: PearlCard, _ game: GameModel) -> some View {
    if card.favorite == true {
        Button("Retirer des favoris", systemImage: "heart.slash") { game.toggleFavorite(card) }
        Text("En favori : on la garde.")
    } else {
        Button("Mettre en favori", systemImage: "heart") { game.toggleFavorite(card) }
        if game.player.canSell(serial: card.serial) {
            Button("Revendre · + \(game.catalog.sellDust(card.pearlId)) ✦", systemImage: "sparkles") { game.sell(card) }
        } else if game.player.count(of: card.pearlId) > 1 {
            Text("Ta plus belle avec cette forme, ce reflet ou ce lustre : on la garde.")
        } else {
            Text("Ta seule \(game.catalog.pearl(card.pearlId).name.lowercased()) : on la garde.")
        }
    }
}

/// L'appui long sur un bijou (ligne ou compartiment).
@MainActor @ViewBuilder
func jewelMenu(_ card: JewelCard, _ game: GameModel) -> some View {
    let rarity = game.catalog.jewelRarity(card.jewel.rarityId)
    if game.player.count(ofJewel: rarity.id) > 1 {
        Button("Revendre · + \(game.catalog.sellDust(jewel: rarity.id)) ✦", systemImage: "sparkles") { game.sellJewel(card) }
    } else {
        Text("Ton seul bijou \(rarity.label.lowercased()) : on le garde.")
    }
}
