import PearlCore
import SwiftUI

/// L'Atelier de la Maison : le carnet de Rose (une page par recette), puis l'établi. On y glisse ses perles et la
/// monture, et on fusionne : bouton « Fusionner » sur iPhone classique, refermer le téléphone sur l'iPhone Duo.
/// Le Core décide de tout (perles permises, prix, étoiles, valeur) ; la vue montre et transmet les gestes.
struct AtelierView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var recipe: Recipe?
    /// La dernière page ouverte : la presse reste dessus pendant que le carnet revient la couvrir.
    @State private var lastRecipe: Recipe?

    private static let wood = LinearGradient(colors: [Color(hex: "#3b2619"), Color(hex: "#150c08")], startPoint: .top, endPoint: .bottom)
    private static let paper = Color(hex: "#F6EEDC"), ink = Color(hex: "#3A2A22")

    var body: some View {
        ZStack {
            Self.wood.ignoresSafeArea()
            // L'établi est là dès l'entrée, sous le carnet : le moteur 3D met quelques secondes à démarrer, et la presse
            // doit être prête quand on choisit une page. Une seule presse pour toutes les pages.
            if let shown = recipe ?? lastRecipe ?? game.recipes.first {
                AtelierBench(recipe: shown, active: recipe != nil) { withAnimation(reduceMotion ? nil : .snappy) { self.recipe = nil } }
                    .allowsHitTesting(recipe != nil)
                    .accessibilityHidden(recipe == nil)
            }
            if recipe == nil {
                notebook.background(Self.wood.ignoresSafeArea()).transition(.move(edge: .leading))
            }
        }
        .foregroundStyle(.white)
        .onAppear { game.atelierShown = true }
        .onDisappear { game.atelierShown = false }
        #if DEBUG
        .overlay(alignment: .top) {
            if SimulatedHingeSlider.isEnabled { SimulatedHingeSlider { game.hingeChanged(degrees: $0) }.frame(width: 220).opacity(0.85) }
        }
        #endif
    }

    // MARK: - Le carnet

    private var notebook: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Button { dismiss() } label: { Label("La Maison", systemImage: "chevron.down") }
                    .buttonStyle(GlassButtonStyle(compact: true))
                    .fixedSize()
                VStack(alignment: .leading, spacing: 2) {
                    Text("Le carnet de Rose").font(.system(.title, design: .serif).weight(.semibold))
                    Text("Choisis une page, pose tes perles sur l’établi.").font(.subheadline).opacity(0.75)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                ForEach(game.recipes) { recipe in page(recipe) }
                if let level = game.nextRecipeLevel {
                    Label { Text("Prochaine page au niveau \(level)") } icon: { Image(systemName: "book.pages") }
                        .font(.subheadline)
                        .opacity(0.8)
                }
            }
            .padding(16)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
            .padding(.top, game.foldY ?? 0)
            .besideFold(game.foldX)
        }
    }

    private func page(_ recipe: Recipe) -> some View {
        let have = game.craftCandidates(for: recipe).count
        let metal = game.catalog.metal(recipe.metal)
        let price = metal?.price ?? 0
        return Button {
            game.audio.tap()
            lastRecipe = recipe
            withAnimation(reduceMotion ? nil : .snappy) { self.recipe = recipe }
        } label: {
            HStack(spacing: 14) {
                CreationThumb(look: CreationArt.Look(recipe, cards: Array(repeating: nil, count: recipe.count), catalog: game.catalog), size: 84)
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.name).font(.system(.title3, design: .serif).weight(.semibold)).multilineTextAlignment(.leading)
                    need(have >= recipe.count, Text("\(GameText.recipeNeed(recipe, catalog: game.catalog)) · \(have) en collection"))
                    need(game.player.dust >= price, Text("Monture : \(metal?.name ?? "") · \(price) ✦"))
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote).opacity(0.5)
            }
            .padding(12)
            .foregroundStyle(Self.ink)
            .background(Self.paper, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: 8, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Ouvrir la page et aller à l’établi")
    }

    private func need(_ met: Bool, _ text: Text) -> some View {
        Label { text } icon: { Image(systemName: met ? "checkmark.circle.fill" : "circle.dashed") }
            .font(.footnote.weight(.medium))
            .opacity(met ? 0.85 : 0.6)
            .multilineTextAlignment(.leading)
    }
}

/// Une création en petit, sur son velours (carnet, collection).
struct CreationThumb: View {
    let look: CreationArt.Look
    var size: CGFloat = 60
    /// Sans son carré de velours (présentoir de la collection, déjà en velours).
    var plain = false
    /// Le modèle à suivre, estompé (établi, avant que la monture soit posée).
    var dim = false

    var body: some View {
        Canvas { context, canvasSize in
            let c = Canvas2D(context), side = Double(min(canvasSize.width, canvasSize.height)) / 2
            c.translate(Double(canvasSize.width) / 2, Double(canvasSize.height) / 2)
            c.scale(side * 0.88, side * 0.88)
            CreationArt.draw(c, look, pearls: !dim)
        }
        .frame(width: size, height: size)
        .background(RadialGradient(colors: [Color(hex: "#3b3f5c"), Color(hex: "#14161f")], center: .center, startRadius: 2, endRadius: size * 0.7)
            .opacity(plain ? 0 : 1), in: RoundedRectangle(cornerRadius: size * 0.2, style: .continuous))
        .accessibilityHidden(true)
    }
}

// MARK: - L'établi

/// L'établi d'une recette, en version simple (2D) : un plateau de velours avec le bijou à faire et un creux par perle.
/// On y glisse ses perles (leurs vraies photos) et la monture (le bijou s'allume), puis on fusionne.
/// La presse en 3D (`Art/Atelier3D`) est gardée de côté pour une version plus stylisée.
private struct AtelierBench: View {
    @Environment(GameModel.self) private var game
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let recipe: Recipe
    /// La page est ouverte (sinon l'établi attend, caché sous le carnet).
    var active: Bool
    var onBack: () -> Void

    enum Item: Equatable { case pearl(Int), mount }
    /// Ce que le doigt promène. `target` : l'emplacement qui l'attire (`Self.mountTarget` pour le plateau de la monture).
    struct Drag: Equatable {
        var item: Item
        var at: CGPoint
        var moved = false
        var target: Int?
    }
    /// Une perle gardée par la revente, que le joueur veut sertir : on lui demande d'abord.
    struct KeptAsk { var serial: Int; var slot: Int }
    enum Phase { case building, fusing, set, card }

    @State private var slots: [Int?]
    @State private var mountPlaced = false
    @GestureState private var drag: Drag?
    /// Le dernier emplacement senti pendant le glisser (nil : rien en main).
    @State private var felt: Int?
    @State private var page = 0
    /// Où tient le plateau à l'écran ; les emplacements en découlent (`layout`).
    @State private var benchRect = CGRect.zero
    /// Les perles posées, gardées telles quelles : elles restent à l'écran pendant la fusion, quand le Core les a déjà prises.
    @State private var placedCards: [Int: PearlCard] = [:]
    @State private var keptAsk: KeptAsk?
    @State private var phase = Phase.building
    /// La fusion à l'écran : les perles filent vers le bijou, puis un éclair.
    @State private var merging = false
    @State private var flash = false
    @State private var crafted: CraftedCard?
    /// Le toucher qui vient de poser la monture ne la reprend pas dans la foulée.
    @State private var mountDroppedAt = Date.distantPast

    private static let mountTarget = -1, noTarget = -2
    /// Le fantôme tenu au-dessus du doigt, pour qu'on le voie.
    private static let lift = 34.0
    /// Les perles rejoignent le bijou, puis il se laisse voir avant sa carte (s).
    private static let mergeSeconds = 0.6, admireSeconds = 0.8
    /// Écart entre deux creux du plateau.
    private static let wellSpacing = 60.0

    init(recipe: Recipe, active: Bool, onBack: @escaping () -> Void) {
        self.recipe = recipe
        self.active = active
        self.onBack = onBack
        _slots = State(initialValue: Array(repeating: nil, count: recipe.count))
    }

    /// Les emplacements de la page ; vides tant que l'état n'a pas suivi un changement de page.
    private var cells: [Int?] { slots.count == recipe.count ? slots : Array(repeating: nil, count: recipe.count) }

    /// Établi vide : nouvelle page, ou retour au carnet.
    private func reset() {
        game.cancelPress()
        slots = Array(repeating: nil, count: recipe.count)
        mountPlaced = false
        felt = nil
        page = 0
        keptAsk = nil
        crafted = nil
        phase = .building
        merging = false
        flash = false
        placedCards = [:]
    }

    // MARK: État lu dans le Core

    private var candidates: [CraftCandidate] { game.craftCandidates(for: recipe) }
    private var serials: [Int] { cells.compactMap { $0 } }
    private var isFull: Bool { serials.count == recipe.count }
    private var metal: Metal? { game.catalog.metal(recipe.metal) }
    private var price: Int { metal?.price ?? 0 }
    private var canPay: Bool { game.player.dust >= price }
    private var isReady: Bool { isFull && mountPlaced && game.craftBlocker(recipe, serials: serials) == nil }
    /// La charnière fait le geste : Duo ouvert, en mode charnière.
    private var byHinge: Bool { game.hasHinge && game.hingeOpen }
    private var isArmed: Bool { game.pressReadyUntil != nil }

    /// iPhone classique (ou Duo joué au pouce) ; Duo ouvert : perles et bijou de part et d'autre du pli.
    enum Arrangement { case thumb, fold, foldAcross }
    private var arrangement: Arrangement {
        if game.foldY != nil { return .foldAcross }
        return game.foldX != nil && game.hasHinge ? .fold : .thumb
    }

    private func look() -> CreationArt.Look {
        if let crafted { return CreationArt.Look(crafted, catalog: game.catalog) }
        return CreationArt.Look(recipe, cards: cells.map { serial in serial.flatMap { placedCards[$0] } }, catalog: game.catalog)
    }

    // MARK: Mise en page

    /// Où tient chaque bloc, dans l'écran entier. Rien sur le pli du Duo.
    struct Frames {
        var header: CGRect, bench: CGRect, tray: CGRect, controls: CGRect
    }

    private func frames(_ size: CGSize, _ insets: EdgeInsets) -> Frames {
        var safe = CGRect(x: insets.leading + 12, y: insets.top + 6, width: size.width - insets.leading - insets.trailing - 24,
                          height: size.height - insets.top - insets.bottom - 14)
        let headerH = 46.0, trayH = 104.0, controlsH = 150.0, away = 16.0
        switch arrangement {
        case .thumb:
            // iPhone classique ; Duo ouvert joué au pouce : tout du même côté du pli.
            if let fold = game.foldX { safe = CGRect(x: fold + away, y: safe.minY, width: safe.maxX - fold - away, height: safe.height) }
            let header = CGRect(x: safe.minX, y: safe.minY, width: safe.width, height: headerH)
            let controls = CGRect(x: safe.minX, y: safe.maxY - controlsH, width: safe.width, height: controlsH)
            let tray = CGRect(x: safe.minX, y: controls.minY - trayH - 8, width: safe.width, height: trayH)
            return Frames(header: header, bench: CGRect(x: safe.minX, y: header.maxY + 4, width: safe.width, height: tray.minY - header.maxY - 10),
                          tray: tray, controls: controls)
        case .fold:
            // Duo ouvert : les perles à gauche du pli, le bijou et sa monture à droite.
            let fold = game.foldX ?? size.width / 2, half = min(fold - safe.minX, safe.maxX - fold)
            let header = CGRect(x: fold + away, y: safe.minY, width: safe.maxX - fold - away, height: headerH)
            let bottom = max(trayH, controlsH)
            return Frames(header: header,
                          bench: CGRect(x: fold - half, y: header.maxY + 4, width: half * 2, height: safe.maxY - bottom - header.maxY - 14),
                          tray: CGRect(x: safe.minX, y: safe.maxY - bottom, width: fold - away - safe.minX, height: trayH),
                          controls: CGRect(x: fold + away, y: safe.maxY - bottom, width: safe.maxX - fold - away, height: controlsH))
        case .foldAcross:
            // Pli horizontal : les plateaux à gauche, de part et d'autre du pli ; à droite, les perles au-dessus, les boutons dessous.
            let fold = game.foldY ?? size.height / 2, half = min(fold - safe.minY, safe.maxY - fold)
            let column = min(300, safe.width * 0.42), x = safe.maxX - column
            return Frames(header: CGRect(x: x, y: safe.minY, width: column, height: headerH),
                          bench: CGRect(x: safe.minX, y: fold - half, width: safe.width - column - 12, height: half * 2),
                          tray: CGRect(x: x, y: fold - away - trayH, width: column, height: trayH),
                          controls: CGRect(x: x, y: fold + away, width: column, height: min(controlsH, safe.maxY - fold - away)))
        }
    }

    var body: some View {
        // Les marges sûres d'abord, puis tout l'écran : tous les blocs se placent dans le même repère.
        GeometryReader { outer in
            let insets = outer.safeAreaInsets
            GeometryReader { proxy in
                let frames = frames(proxy.size, insets), candidates = candidates
                ZStack(alignment: .topLeading) {
                    board
                    seats(candidates)
                    place(header, in: frames.header)
                    if phase == .building {
                        place(tray(candidates, width: frames.tray.width), in: frames.tray)
                        place(controls, in: frames.controls)
                    }
                    if let drag { ghost(drag, candidates) }
                    if phase == .card, let crafted { cardPanel(crafted) }
                }
                .coordinateSpace(.named("bench"))
                .onChange(of: frames.bench, initial: true) { _, rect in benchRect = rect }
                .onChange(of: proxy.size.width, initial: true) { _, width in
                    // Outil de test (`-SimulatedFold`) : un pli au milieu, comme l'écran intérieur du Duo.
                    if HingeInput.simulatedFold { game.foldChanged(x: width / 2) }
                }
            }
            .ignoresSafeArea()
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .alert(Text("Perle gardée"), isPresented: Binding(get: { keptAsk != nil }, set: { if !$0 { keptAsk = nil } }), presenting: keptAsk) { ask in
            Button("La sertir quand même") { set(ask.serial, in: ask.slot) }
            Button("Annuler", role: .cancel) {}
        } message: { _ in
            Text("C’est l’une de tes plus belles perles de cette sorte : la revente la garde toujours. Sertie, elle quittera ta collection.")
        }
        // Le délai du « Prêt » passe sans que le téléphone se referme : plus rien ne fusionne.
        .task(id: game.pressReadyUntil) {
            guard let until = game.pressReadyUntil else { return }
            try? await Task.sleep(for: .seconds(max(0, until.timeIntervalSinceNow)))
            if !Task.isCancelled { game.cancelPress() }
        }
        // iPhone Duo : la presse vient de se refermer avec le téléphone ; la création attend qu'il se rouvre.
        .onChange(of: game.hingeCrafted) { _, card in
            guard let card else { return }
            crafted = card
            phase = .set
            showCardWhenOpen()
        }
        .onChange(of: game.hingeOpen) { _, _ in showCardWhenOpen() }
        .onChange(of: recipe.id) { _, _ in reset() }
        .onChange(of: active) { _, active in if !active { reset() } }
    }

    private func place(_ view: some View, in rect: CGRect) -> some View {
        view.frame(width: max(0, rect.width), height: max(0, rect.height)).offset(x: rect.minX, y: rect.minY)
    }

    // MARK: Le plateau

    /// Où tombent les creux et le bijou, à l'écran. De la mise en page seulement.
    struct Board {
        var panels: [CGRect] = []
        var slots: [CGPoint] = []
        var slotRadius = 20.0
        var mount = CGPoint.zero
        var jewelSide = 120.0
    }

    private var layout: Board {
        let bench = benchRect, n = recipe.count, rows = n > 4 ? 2 : 1, perRow = (n + rows - 1) / rows
        guard bench.width > 40, bench.height > 40 else { return Board() }
        func spacing(_ width: Double) -> Double { min(Self.wellSpacing, (width - 16) / Double(perRow)) }
        // Les creux, rangée par rangée, centrés dans `rect`.
        func wells(in rect: CGRect) -> [CGPoint] {
            let step = spacing(rect.width), top = rect.midY - Double(rows - 1) * step / 2
            return (0..<n).map { i in
                let row = i / perRow, inRow = min(perRow, n - row * perRow)
                return CGPoint(x: rect.midX + (Double(i % perRow) - Double(inRow - 1) / 2) * step, y: top + Double(row) * step)
            }
        }
        switch arrangement {
        case .thumb:
            // Le bijou en haut du plateau, les creux dessous.
            let panel = bench.insetBy(dx: 4, dy: 2), step = spacing(panel.width), zone = Double(rows) * step + 14
            let side = max(60, min(panel.width * 0.72, panel.height - zone - 12))
            return Board(panels: [panel], slots: wells(in: CGRect(x: panel.minX, y: panel.maxY - zone, width: panel.width, height: zone)),
                         slotRadius: step * 0.36, mount: CGPoint(x: panel.midX, y: panel.minY + 6 + side / 2), jewelSide: side)
        case .fold, .foldAcross:
            // Deux plateaux, un de chaque côté du pli : les perles d'abord, le bijou ensuite.
            let away = 16.0, across = arrangement == .foldAcross
            let first = across ? CGRect(x: bench.minX, y: bench.minY, width: bench.width, height: bench.height / 2 - away)
                               : CGRect(x: bench.minX + 4, y: bench.minY, width: bench.width / 2 - away - 4, height: bench.height)
            let second = across ? CGRect(x: bench.minX, y: bench.midY + away, width: bench.width, height: bench.height / 2 - away)
                                : CGRect(x: bench.midX + away, y: bench.minY, width: bench.width / 2 - away - 4, height: bench.height)
            return Board(panels: [first, second], slots: wells(in: first), slotRadius: spacing(first.width) * 0.36,
                         mount: CGPoint(x: second.midX, y: second.midY), jewelSide: max(60, min(second.width, second.height) * 0.78))
        }
    }

    /// Le plateau : velours, bijou à faire (estompé, puis en pleine lumière quand la monture est posée), un creux par
    /// perle avec la vraie photo de la perle posée. À la fusion, les perles filent vers le bijou.
    private var board: some View {
        let layout = layout, lit = mountPlaced || crafted != nil, radius = layout.slotRadius
        let velvet = RoundedRectangle(cornerRadius: Showcase.trayRadius, style: .continuous)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(layout.panels.enumerated()), id: \.offset) { _, panel in
                velvet.fill(LinearGradient(colors: Showcase.pearlVelvet, startPoint: .top, endPoint: .bottom))
                    .overlay(velvet.strokeBorder(LinearGradient(colors: [Palette.gold, Palette.gold.opacity(0.45)], startPoint: .top, endPoint: .bottom), lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
                    .frame(width: panel.width, height: panel.height)
                    .offset(x: panel.minX, y: panel.minY)
            }
            if !layout.panels.isEmpty {
                // Le bijou : la monture posée l'allume.
                CreationThumb(look: look(), size: layout.jewelSide, plain: true, dim: !lit)
                    .background {
                        Circle().fill(RadialGradient(colors: [Color(hex: metal?.color ?? "#ffffff").opacity(lit ? 0.35 : 0), .clear], center: .center,
                                                     startRadius: 0, endRadius: layout.jewelSide * 0.6))
                    }
                    .scaleEffect(flash ? 1.14 : lit ? 1 : 0.94)
                    .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.4), value: lit)
                    .position(layout.mount)
                if drag?.item == .mount {
                    ring(layout.jewelSide * 0.46, lit: drag?.target == Self.mountTarget).position(layout.mount)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { index, serial in
                    if index < layout.slots.count {
                        let at = layout.slots[index]
                        Circle().fill(Color.black.opacity(0.32).shadow(.inner(color: .black.opacity(0.7), radius: 4, y: 2)))
                            .frame(width: radius * 2.3, height: radius * 2.3)
                            .position(at)
                        if let card = serial.flatMap({ placedCards[$0] }), phase == .building || phase == .fusing {
                            let pearl = game.catalog.pearl(card.pearlId)
                            PearlThumb(look: PearlLook(pearl, traits: card.traits, catalog: game.catalog), glow: pearl.glow, size: radius * 1.5, cracked: card.cracked)
                                .scaleEffect(merging ? 0.3 : 1)
                                .opacity(merging ? 0 : 1)
                                .position(merging ? layout.mount : at)
                                .transition(.scale(scale: 1.5).combined(with: .opacity))
                        } else if phase == .building {
                            ring(radius, lit: drag?.target == index).position(at)
                        }
                    }
                }
                // L'éclair de la fusion.
                Circle().fill(RadialGradient(colors: [.white, .white.opacity(0)], center: .center, startRadius: 0, endRadius: layout.jewelSide * 0.8))
                    .frame(width: layout.jewelSide * 1.6, height: layout.jewelSide * 1.6)
                    .blendMode(.plusLighter)
                    .opacity(flash ? 0.9 : 0)
                    .position(layout.mount)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Par-dessus le plateau : de quoi reprendre ce qu'on a posé (toucher une perle posée, ou le bijou, la rend).
    @ViewBuilder
    private func seats(_ candidates: [CraftCandidate]) -> some View {
        if phase == .building {
            ForEach(Array(cells.enumerated()), id: \.offset) { index, serial in
                if index < layout.slots.count {
                    if let serial {
                        let side = max(44, layout.slotRadius * 2.3)
                        Button { remove(slot: index) } label: { Color.clear.frame(width: side, height: side).contentShape(Circle()) }
                            .position(layout.slots[index])
                            .accessibilityLabel(Text("Emplacement \(index + 1) : \(pearlLabel(candidates.first { $0.card.serial == serial }))"))
                            .accessibilityHint("Reprendre la perle")
                    }
                }
            }
            if mountPlaced {
                Button { removeMount() } label: { Color.clear.frame(width: layout.jewelSide * 0.7, height: layout.jewelSide * 0.7).contentShape(Circle()) }
                    .position(layout.mount)
                    .accessibilityLabel(Text("Monture posée"))
                    .accessibilityHint("Reprendre la monture")
            }
        }
    }

    private func ring(_ radius: Double, lit: Bool) -> some View {
        Circle()
            .stroke(Palette.gold.opacity(lit ? 1 : 0.55), style: StrokeStyle(lineWidth: lit ? 3 : 1.5, dash: lit ? [] : [5, 5]))
            .background(Circle().fill(Palette.gold.opacity(lit ? 0.28 : 0)))
            .frame(width: radius * 2, height: radius * 2)
            .scaleEffect(lit ? 1.18 : 1)
            .animation(reduceMotion ? nil : .snappy(duration: 0.18), value: lit)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: En-tête

    private var header: some View {
        HStack(spacing: 10) {
            Button {
                game.cancelPress()
                onBack()
            } label: { Label("Carnet", systemImage: "chevron.left") }
                .buttonStyle(GlassButtonStyle(compact: true))
                .fixedSize()
                .disabled(phase == .fusing)
            Text(recipe.name)
                .font(.system(.headline, design: .serif))
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .shadow(color: .black.opacity(0.6), radius: 5)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Text(verbatim: "\(game.player.dust) ✦")
                .font(.subheadline.weight(.bold).monospacedDigit())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .glass(Capsule())
                .accessibilityLabel(Text("\(game.player.dust) de poussière d’or"))
        }
    }

    // MARK: Le plateau des perles

    private func tray(_ candidates: [CraftCandidate], width: CGFloat) -> some View {
        let free = candidates.filter { !cells.contains($0.card.serial) }
        let perPage = max(3, Int((width - 96) / 54)), pages = max(1, (free.count + perPage - 1) / perPage), page = min(self.page, pages - 1)
        let shown = free.dropFirst(page * perPage).prefix(perPage)
        return VStack(spacing: 4) {
            HStack {
                Text(verbatim: "\(GameText.recipeNeed(recipe, catalog: game.catalog)) · \(serials.count) / \(recipe.count)")
                    .font(.footnote.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if pages > 1 { Text(verbatim: "\(page + 1) / \(pages)").font(.caption.monospacedDigit()).opacity(0.7) }
            }
            HStack(spacing: 2) {
                arrow("chevron.left", Text("Perles précédentes"), enabled: page > 0) { self.page = page - 1 }.opacity(pages > 1 ? 1 : 0)
                Spacer(minLength: 0)
                if shown.isEmpty {
                    Text(isFull ? "Toutes les perles sont posées." : "Plus de perle de cette sorte : retourne pêcher.")
                        .font(.footnote)
                        .opacity(0.8)
                        .multilineTextAlignment(.center)
                }
                ForEach(shown) { candidate in pearlChip(candidate) }
                Spacer(minLength: 0)
                arrow("chevron.right", Text("Perles suivantes"), enabled: page < pages - 1) { self.page = page + 1 }.opacity(pages > 1 ? 1 : 0)
            }
            .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .glassPanel(cornerRadius: 20, shade: 0.4)
    }

    private func arrow(_ symbol: String, _ label: Text, enabled: Bool, _ action: @escaping () -> Void) -> some View {
        Button {
            game.audio.tap()
            action()
        } label: {
            Image(systemName: symbol).font(.body.weight(.bold)).frame(width: 36, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.3)
        .disabled(!enabled)
        .accessibilityLabel(label)
    }

    /// Une perle du plateau : on la glisse jusqu'à un emplacement, ou on la touche (elle va au premier libre).
    private func pearlChip(_ candidate: CraftCandidate) -> some View {
        let card = candidate.card, pearl = game.catalog.pearl(card.pearlId), held = drag?.item == .pearl(card.serial)
        return VStack(spacing: 0) {
            PearlThumb(look: PearlLook(pearl, traits: card.traits, catalog: game.catalog), glow: pearl.glow, size: 21, cracked: card.cracked)
                .overlay(alignment: .topTrailing) {
                    if candidate.kept { Image(systemName: "lock.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(Palette.gold).padding(4) }
                }
            Text(verbatim: card.lustre.rawValue).font(.caption2.weight(.bold)).opacity(0.85)
        }
        .frame(width: 50)
        .opacity(held ? 0.25 : isFull ? 0.45 : 1)
        .contentShape(Rectangle())
        .gesture(dragging(.pearl(card.serial)))
        .accessibilityElement()
        .accessibilityLabel(Text(pearlLabel(candidate)))
        .accessibilityHint("Poser la perle sur l’établi")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { drop(.pearl(card.serial), on: nil) }
    }

    private func pearlLabel(_ candidate: CraftCandidate?) -> String {
        guard let candidate else { return "" }
        let card = candidate.card, name = GameText.pearlName(game.catalog.pearl(card.pearlId).name, cracked: card.cracked)
        let lustre = card.lustre.rawValue
        let base = String(localized: "\(name), lustre \(lustre)", comment: "Perle du plateau de l'atelier, pour VoiceOver")
        return candidate.kept ? base + ", " + String(localized: "gardée par la revente", comment: "Perle que la revente ne vend jamais") : base
    }

    // MARK: La monture, l'aperçu, le bouton

    private var controls: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                mountChip
                status.frame(maxWidth: .infinity, alignment: .leading)
            }
            if isArmed, let until = game.pressReadyUntil {
                // iPhone Duo, prêt : rien ne part tant que le téléphone ne se referme pas.
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    let left = max(0, Int(until.timeIntervalSince(timeline.date).rounded(.up)))
                    Label { Text("Referme ton iPhone pour sertir · \(left) s") } icon: { Image(systemName: "iphone.gen3.radiowaves.left.and.right") }
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Palette.gold)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                Button("Annuler") { game.cancelPress() }.buttonStyle(GlassButtonStyle(compact: true))
            } else {
                Text("Fusionner consomme tes perles et \(price) ✦.")
                    .font(.caption)
                    .opacity(isReady ? 0.85 : 0.5)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.center)
                if byHinge {
                    Button("Prêt") { game.armPress(recipe, serials: serials) }
                        .buttonStyle(PearlButtonStyle())
                        .disabled(!isReady)
                        .opacity(isReady ? 1 : 0.6)
                        .accessibilityHint("Ensuite, referme ton iPhone pour sertir")
                } else {
                    Button("Fusionner") { fuse() }
                        .buttonStyle(PearlButtonStyle())
                        .disabled(!isReady)
                        .opacity(isReady ? 1 : 0.6)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .glassPanel(cornerRadius: 20, rim: isArmed ? Palette.gold : nil, shade: 0.4)
    }

    /// La monture : une bobine du métal de la recette, à glisser sur le plateau de devant.
    private var mountChip: some View {
        let color = Color(hex: metal?.color ?? "#d9dde2")
        return VStack(spacing: 2) {
            ZStack {
                Circle().fill(RadialGradient(colors: [.white, color, color.opacity(0.55)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: 24))
                Circle().strokeBorder(Color(hex: "#7a5233"), lineWidth: 4)
                Circle().fill(Color(hex: "#2a1a10")).frame(width: 9, height: 9)
                if mountPlaced { Image(systemName: "checkmark").font(.caption.weight(.heavy)).foregroundStyle(Lagoon.abyss) }
            }
            .frame(width: 42, height: 42)
            .shadow(color: .black.opacity(0.4), radius: 4, y: 3)
            Text(verbatim: "\(price) ✦").font(.caption2.weight(.bold).monospacedDigit())
        }
        .opacity(drag?.item == .mount ? 0.25 : canPay ? 1 : 0.4)
        .contentShape(Rectangle())
        // Pas encore posée : on la glisse (ou on la touche). Posée : la toucher la reprend.
        .gesture(dragging(.mount), including: canPay && !mountPlaced ? .all : .none)
        .onTapGesture { if mountPlaced, Date().timeIntervalSince(mountDroppedAt) > 0.4 { removeMount() } }
        .accessibilityElement()
        .accessibilityLabel(Text("Monture : \(metal?.name ?? "") · \(price) ✦"))
        .accessibilityValue(mountPlaced ? Text("Posée") : Text("À poser"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { if mountPlaced { removeMount() } else { drop(.mount, on: nil) } }
    }

    /// Ce qui manque encore, ou la note promise par les perles posées (le Core la calcule).
    @ViewBuilder private var status: some View {
        if isFull, let preview = game.craftPreview(recipe, serials: serials) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: String(repeating: "★", count: preview.stars) + String(repeating: "☆", count: 5 - preview.stars))
                    .font(.title3)
                    .foregroundStyle(Palette.gold)
                    .accessibilityLabel(Text("\(preview.stars) étoiles sur 5"))
                Group {
                    if !canPay { Text("Il te manque \(price - game.player.dust) ✦ pour la monture.") }
                    else if !mountPlaced { Text("Pose la monture · valeur \(Int(preview.value))") }
                    else { Text("Valeur \(Int(preview.value))") }
                }
                .font(.footnote.weight(.semibold))
                // Pas de fondu entre deux textes : on les lirait superposés.
                .animation(nil, value: mountPlaced)
            }
        } else {
            Text(candidates.count < recipe.count ? "Il te manque des perles pour cette page." : "Glisse tes perles sur le velours, ou touche-les.")
                .font(.footnote.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Glisser-déposer

    /// Le glisser d'une perle ou de la monture. Son état est remis à zéro par le système si le geste est interrompu
    /// (appel, geste d'iOS) : rien ne reste collé sous le doigt.
    private func dragging(_ item: Item) -> some Gesture {
        func state(_ value: DragGesture.Value) -> Drag {
            let moved = hypot(value.translation.width, value.translation.height) > 10
            let target = moved ? target(for: item, near: CGPoint(x: value.location.x, y: value.location.y - Self.lift)) : nil
            return Drag(item: item, at: value.location, moved: moved, target: target)
        }
        return DragGesture(minimumDistance: 0, coordinateSpace: .named("bench"))
            .updating($drag) { value, drag, _ in if phase == .building { drag = state(value) } }
            .onChanged { value in
                guard phase == .building else { return }
                // Ce qu'on sent : un tic en prenant, un autre quand un emplacement attire.
                let target = state(value).target
                if felt == nil { game.feel(.pick) } else if let target, felt != target { game.feel(.magnet) }
                felt = target ?? Self.noTarget
            }
            .onEnded { value in
                felt = nil
                // Lâché sur un emplacement : posé. Simple toucher : au premier emplacement libre. Sinon, retour au plateau.
                let ended = state(value)
                if ended.target != nil || !ended.moved { drop(item, on: ended.target) }
            }
    }

    /// L'emplacement libre qui attire ce qu'on promène (aimant), s'il y en a un assez près.
    private func target(for item: Item, near point: CGPoint) -> Int? {
        switch item {
        case .mount:
            guard !mountPlaced else { return nil }
            return hypot(point.x - layout.mount.x, point.y - layout.mount.y) < max(54, layout.jewelSide * 0.55) ? Self.mountTarget : nil
        case .pearl:
            let free = cells.indices.filter { cells[$0] == nil && $0 < layout.slots.count }
            let nearest = free.min { distance(point, $0) < distance(point, $1) }
            return nearest.flatMap { distance(point, $0) < max(44, layout.slotRadius * 2.4) ? $0 : nil }
        }
    }

    private func distance(_ point: CGPoint, _ slot: Int) -> Double {
        hypot(point.x - layout.slots[slot].x, point.y - layout.slots[slot].y)
    }

    /// Pose une perle ou la monture ; `target` nil : au premier emplacement libre (toucher, VoiceOver).
    private func drop(_ item: Item, on target: Int?) {
        guard phase == .building else { return }
        switch item {
        case .mount:
            guard canPay, !mountPlaced else { return }
            game.cancelPress()
            withAnimation(reduceMotion ? nil : .snappy) { mountPlaced = true }
            mountDroppedAt = .now
            game.feel(.drop(slot: recipe.count))
        case .pearl(let serial):
            guard slots.count == recipe.count, let slot = target ?? slots.firstIndex(of: nil), slots.indices.contains(slot), slots[slot] == nil,
                  let candidate = candidates.first(where: { $0.card.serial == serial }) else { return }
            // Une perle que la revente garde : le joueur doit le savoir avant de la sertir.
            if candidate.kept { keptAsk = KeptAsk(serial: serial, slot: slot) } else { set(serial, in: slot) }
        }
    }

    private func set(_ serial: Int, in slot: Int) {
        guard slots.indices.contains(slot), slots[slot] == nil, !slots.contains(serial) else { return }
        game.cancelPress()
        placedCards[serial] = candidates.first { $0.card.serial == serial }?.card
        withAnimation(reduceMotion ? nil : .spring(duration: 0.3, bounce: 0.35)) { slots[slot] = serial }
        game.feel(.drop(slot: slot))
    }

    private func remove(slot: Int) {
        guard slots.indices.contains(slot) else { return }
        game.cancelPress()
        slots[slot] = nil
        game.feel(.remove)
    }

    private func removeMount() {
        game.cancelPress()
        mountPlaced = false
        game.feel(.remove)
    }

    /// Ce que le doigt tient : agrandi, avec son ombre, au-dessus du doigt ; il saute sur l'emplacement qui l'attire.
    private func ghost(_ drag: Drag, _ candidates: [CraftCandidate]) -> some View {
        let at: CGPoint = switch drag.target {
        case Self.mountTarget?: layout.mount
        case let slot?: layout.slots[slot]
        case nil: CGPoint(x: drag.at.x, y: drag.at.y - (drag.moved ? Self.lift : 0))
        }
        return Group {
            switch drag.item {
            case .mount:
                let color = Color(hex: metal?.color ?? "#d9dde2")
                Circle().fill(RadialGradient(colors: [.white, color, color.opacity(0.55)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: 26))
                    .overlay(Circle().strokeBorder(Color(hex: "#7a5233"), lineWidth: 4))
                    .frame(width: 46, height: 46)
            case .pearl(let serial):
                if let card = candidates.first(where: { $0.card.serial == serial })?.card {
                    let pearl = game.catalog.pearl(card.pearlId)
                    PearlThumb(look: PearlLook(pearl, traits: card.traits, catalog: game.catalog), glow: pearl.glow, size: 24, cracked: card.cracked)
                }
            }
        }
        .scaleEffect(drag.target == nil ? 1.3 : 1.05)
        .shadow(color: .black.opacity(0.55), radius: drag.target == nil ? 12 : 4, y: drag.target == nil ? 14 : 3)
        .position(at)
        .animation(reduceMotion ? nil : .snappy(duration: 0.16), value: drag.target)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: La fusion

    /// Bouton « Fusionner » : le Core sertit tout de suite (rien ne se perd si l'app se ferme), l'écran le montre ensuite.
    private func fuse() {
        guard phase == .building, isReady, let card = game.craft(recipe, serials: serials) else { return }
        crafted = card
        Task {
            if reduceMotion {
                phase = .set
                game.feel(.fuse)
                try? await Task.sleep(for: .seconds(0.5))
            } else {
                // Les perles filent vers le bijou, un éclair, puis le bijou seul sur son velours.
                phase = .fusing
                withAnimation(.easeIn(duration: Self.mergeSeconds)) { merging = true }
                try? await Task.sleep(for: .seconds(Self.mergeSeconds))
                game.feel(.fuse)
                withAnimation(.easeOut(duration: 0.15)) { flash = true }
                try? await Task.sleep(for: .seconds(0.18))
                phase = .set
                withAnimation(.easeOut(duration: 0.5)) { flash = false }
                try? await Task.sleep(for: .seconds(Self.admireSeconds))
            }
            showCard(card)
        }
    }

    /// iPhone Duo : le bijou serti téléphone fermé se montre quand il se rouvre.
    private func showCardWhenOpen() {
        guard let card = game.hingeCrafted, game.hingeOpen, phase == .set else { return }
        Task {
            try? await Task.sleep(for: .seconds(0.6))
            showCard(card)
        }
    }

    private func showCard(_ card: CraftedCard) {
        guard phase != .card else { return }
        game.acknowledgeHingeCraft()
        withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.25)) { phase = .card }
        game.feel(.reveal(stars: card.stars))
    }

    /// La carte de la création monte depuis le bas, avec sa gerbe ; d'ici on la partage ou on la met en vitrine.
    private func cardPanel(_ card: CraftedCard) -> some View {
        let content = PearlCardView.Content.creation(card)
        return ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            GeometryReader { proxy in
                VStack(spacing: 14) {
                    PearlCardView(content: content, width: min(300, proxy.size.width - 48, (proxy.size.height - 190) * 63 / 88))
                        .cardTilt()
                        .background {
                            RevealBurst(glow: game.catalog.pearl(card.pearls.first?.pearlId ?? "white").glow, tier: [0, 1, 1, 2, 3][min(max(card.stars - 1, 0), 4)])
                                .frame(width: 700, height: 900)
                        }
                    // Moitié d'écran du Duo : les boutons l'un sous l'autre si la place manque.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) { cardButtons(card, content) }
                        VStack(spacing: 8) { cardButtons(card, content) }
                    }
                    Button("Continuer") { onBack() }.buttonStyle(PearlButtonStyle()).padding(.horizontal, 24)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .besideFold(game.foldX)
            .padding(.top, game.foldY ?? 0)
        }
        .transition(.move(edge: .bottom))
    }

    @ViewBuilder
    private func cardButtons(_ card: CraftedCard, _ content: PearlCardView.Content) -> some View {
        let inShowcase = game.showcasedCreation?.serial == card.serial
        if let message = content.shareMessage(game.catalog) {
            ShareLink(item: message) { Label("Partager", systemImage: "square.and.arrow.up") }
                .buttonStyle(GlassButtonStyle(compact: true))
                .fixedSize()
                .simultaneousGesture(TapGesture().onEnded { game.recordShare() })
        }
        Button {
            game.audio.tap()
            game.showcase(creation: inShowcase ? nil : card.serial)
        } label: {
            Label { inShowcase ? Text("En vitrine") : Text("Mettre en vitrine") } icon: { Image(systemName: inShowcase ? "checkmark.seal.fill" : "storefront") }
        }
        .buttonStyle(GlassButtonStyle(compact: true))
        .fixedSize()
    }
}
