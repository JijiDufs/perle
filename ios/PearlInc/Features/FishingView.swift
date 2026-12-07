import SwiftUI
import PearlCore

/// La Pêche : le lagon, l'huître, le geste. Remplit tout l'écran dans chaque pose (docs/duo-gadget.md §5).
struct FishingView: View {
    @Environment(GameModel.self) private var game
    @EnvironmentObject private var auth: AuthViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var showMissions = false
    @State private var showSettings = false
    /// « Ma progression » (toucher l'anneau de niveau).
    @State private var showProgress = false
    @State private var showLagoons = false
    /// Le lagon choisi dans la feuille : on y part quand elle est refermée.
    @State private var chosenLagoon: String?
    /// La bulle sur le stock (première huître après le tutoriel) s'efface toute seule.
    @State private var stockTipExpired = false
    /// Taille de la scène, pour savoir si le doigt touche le poisson voleur.
    @State private var sceneSize = CGSize.zero

    var body: some View {
        ZStack {
            // Le lagon et l'huître dans la même scène, comme dans le prototype : l'horizon et l'ombre suivent l'huître.
            TimelineView(.animation(paused: reduceMotion && game.stage == .playing)) { timeline in
                let oyster = art(at: timeline.date)
                let in3D = shows3D(oyster)
                ZStack {
                    Canvas { context, size in
                        let layout = OysterArt.layout(size: size, look: oyster.look, pose: oyster.pose)
                        LagoonArt(time: reduceMotion ? 0 : oyster.time, focus: layout.focus, style: .of(lagoon: game.player.lagoon)).draw(&context, size: size)
                        if !in3D {
                            oyster.draw(&context, size: size)
                            drawFront(&context, size: size, oyster: oyster, date: timeline.date)
                        }
                    }
                    // Essai 3D : la coquille en volume entre le lagon et ce qui passe devant (reflets, halo, poisson).
                    if in3D {
                        GeometryReader { proxy in
                            let layout = OysterArt.layout(size: proxy.size, look: oyster.look, pose: oyster.pose)
                            let onFold = oyster.pose.isFold
                            // Sur le pli du Duo, le couvercle est à plat (c'est le téléphone qui le soulève) et la perle
                            // n'apparaît qu'à la révélation, comme le dessin 2D (retour d'un testeur, 2026-11-06).
                            Oyster3DView(angle: onFold ? 180 : oyster.angle,
                                         pearl: oyster.pearl?.glow == nil || oyster.pearlTaken || (onFold && !oyster.revealed) ? nil : oyster.pearl,
                                         findId: oyster.pearlTaken || (onFold && !oyster.revealed) ? nil : oyster.findId,
                                         cracked: oyster.cracked,
                                         pearlRadius: oyster.pearlRadius(1), glowHex: oyster.glowColor, seed: oyster.shapeSeed,
                                         skin: game.player.equippedSkin, viewpoint: Self.viewpoint(oyster.pose))
                                // Au pouce, plus haute que large : couché à 180°, le couvercle s'étend loin derrière la charnière.
                                // Vue de dessus (Duo) : un carré de 3 L centré sur la charnière.
                                .frame(width: layout.L * 3, height: layout.L * (oyster.pose == .thumb ? 5.6 : 3))
                                .position(x: layout.hx, y: layout.hy - (oyster.pose == .thumb ? layout.L * 0.54 : 0))
                                .allowsHitTesting(false)
                        }
                        Canvas { context, size in drawFront(&context, size: size, oyster: oyster, date: timeline.date) }
                    }
                }
            }
            .ignoresSafeArea()
            .onGeometryChange(for: CGSize.self) { $0.size } action: { sceneSize = $0 }
            // Outil de test (`-SimulatedFold`) : un pli au milieu de l'écran, comme l'écran intérieur du Duo.
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                if HingeInput.simulatedFold { game.foldChanged(x: width / 2) }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if case .theft = game.stage { tryToCatch(at: value.location) } else { game.drag(translation: value.translation.height) }
                    }
                    .onEnded { _ in game.endDrag() }
            )
            .accessibilityElement()
            .accessibilityLabel("Huître fermée")
            .accessibilityHint("Glisse le doigt vers le haut pour l'ouvrir doucement.")
            .accessibilityAction(named: "Ouvrir l'huître") { game.openForAccessibility() }
            .accessibilityAction(named: game.lagoon.octopus ? "Attraper la pieuvre" : "Attraper le poisson") { game.catchFish() }

            // Premières minutes : la main fantôme montre le geste sur la toute première huître.
            if showsGhostHand {
                GeometryReader { proxy in
                    let layout = OysterArt.layout(size: proxy.size, look: SkinLook(skinId: game.player.equippedSkin))
                    GhostHand(travel: min(170, layout.L * 0.75))
                        .position(x: layout.hx, y: layout.hy + layout.L * 0.1)
                }
                .ignoresSafeArea()
                .transition(.opacity)
            }

            VStack(spacing: 14) {
                ResourceBar(showMissions: $showMissions, showSettings: $showSettings, showProgress: $showProgress)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .opacity(Self.storeShot ? 0 : 1)
                if !game.inTutorial && !Self.storeShot {
                    LagoonChip(showLagoons: $showLagoons)
                        .padding(.horizontal)
                        .besideFold(game.foldX)
                        .frame(height: 34)
                        .transition(.opacity)
                }
                VStack(spacing: 14) {
                    if let coach = coachText {
                        CoachBubble(text: coach)
                            .padding(.horizontal, 24)
                    }
                    Spacer()
                    if showsFoldHint { FoldHint(horizontal: game.foldY != nil).transition(.opacity) }
                    StatusPill(text: statusText, warning: game.tooFast)
                        .opacity(Self.storeShot ? 0 : 1)
                    ObjectiveLines(mission: objectiveMission, guaranteeIn: showsObjective ? game.player.guaranteeIn(tuning: game.tuning) : nil)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                        .opacity(Self.storeShot || duoPrompt ? 0 : 1)
                }
                .besideFold(game.foldX)
                .allowsHitTesting(false)
            }

            // Changement de lagon : le mur de bulles passe par-dessus tout l'écran.
            if let voyage = game.voyage {
                LagoonVoyageView(voyage: voyage)
            }

            if duoPrompt {
                VStack {
                    Spacer()
                    DuoPlayChoice(tip: game.showsDuoTip)
                        .padding(.horizontal, game.foldX == nil ? 24 : 6)
                        .padding(.bottom, 20)
                }
                .besideFold(game.foldX)
                .transition(.opacity)
            }

            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                if game.isTideOut(at: timeline.date) {
                    TideOutView(date: timeline.date)
                        .besideFold(game.foldX)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            if case .theft = game.stage {
                VStack {
                    CoachBubble(text: game.lagoon.octopus ? String(localized: "Une pieuvre ! Touche-la vite pour récupérer ta perle")
                                                         : String(localized: "Un poisson ! Touche-le vite pour récupérer ta perle"))
                        .padding(.horizontal, 24)
                        .padding(.top, 70)
                    Spacer()
                }
                .besideFold(game.foldX)
                .allowsHitTesting(false)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            if case .stolen(let reveal) = game.stage {
                Color(hex: 0x02141A).opacity(0.3).ignoresSafeArea()
                    .transition(.opacity)
                    .allowsHitTesting(false)
                StolenView(reveal: reveal)
                    .besideFold(game.foldX)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
                    .onTapGesture { withAnimation(.snappy) { game.nextOyster() } }
            }

            if case .card(let reveal) = game.stage {
                Color(hex: 0x02141A).opacity(0.3).ignoresSafeArea()
                    .transition(.opacity)
                    .allowsHitTesting(false)
                RevealCardView(reveal: reveal)
                    .besideFold(game.foldX)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
                    .onTapGesture { withAnimation(.snappy) { game.nextOyster() } }
            }

            // Montée de niveau : au moment calme suivant (huître posée, hors tutoriel).
            if let levelUp = game.levelUpToShow {
                Color(hex: 0x02141A).opacity(0.45).ignoresSafeArea()
                    .transition(.opacity)
                LevelUpView(levelUp: levelUp)
                    .besideFold(game.foldX)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.5).combined(with: .opacity))
            }

            // Partie d'avant les succès : ceux déjà remplis, en une fenêtre (après la fête de niveau).
            if let catchUp = game.achievementCatchUpToShow {
                Color(hex: 0x02141A).opacity(0.45).ignoresSafeArea()
                    .transition(.opacity)
                AchievementCatchUpView(catchUp: catchUp)
                    .besideFold(game.foldX)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.5).combined(with: .opacity))
            }

            // Partie d'avant les écrins : les écrins des niveaux déjà franchis, en une fenêtre.
            if let count = game.ecrinCatchUpToShow {
                Color(hex: 0x02141A).opacity(0.45).ignoresSafeArea()
                    .transition(.opacity)
                EcrinCatchUpView(count: count)
                    .besideFold(game.foldX)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.5).combined(with: .opacity))
            }

            // Un succès obtenu : bannière en haut, au moment calme (après la bulle du stock), hors des panneaux.
            if let achievement = game.achievementToShow, coachText == nil, !showProgress, !showMissions, !showSettings {
                VStack {
                    AchievementBanner(achievement: achievement)
                        .padding(.horizontal, game.foldX == nil ? 16 : 6)
                        .padding(.top, 70)
                    Spacer()
                }
                .besideFold(game.foldX)
                .id(achievement.id)
                .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            }

            if showProgress {
                Color(hex: 0x02141A).opacity(0.35).ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture { showProgress = false }
                    .accessibilityHidden(true)
                ProgressPanel(close: { showProgress = false })
                    .besideFold(game.foldX)
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(duration: 0.45, bounce: 0.35), value: game.stage)
        .animation(.spring(duration: 0.5, bounce: 0.3), value: game.levelUpToShow)
        .animation(.spring(duration: 0.5, bounce: 0.3), value: game.achievementCatchUpToShow)
        .animation(.spring(duration: 0.5, bounce: 0.3), value: game.ecrinCatchUpToShow)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.2), value: game.achievementToShow?.id)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.4, bounce: 0.1), value: showProgress)
        .animation(.easeInOut(duration: 0.3), value: coachText)
        .animation(.easeInOut(duration: 0.3), value: showsGhostHand)
        .animation(.easeInOut(duration: 0.3), value: showsFoldHint)
        // Pendant le tutoriel, rien que l'huître : les onglets arrivent avec la première huître libre.
        .toolbar(game.inTutorial || Self.storeShot ? .hidden : .visible, for: .tabBar)
        .animation(.easeInOut(duration: 0.4), value: game.inTutorial)
        // La bulle sur le stock ne commence à s'effacer qu'une fois la fête de niveau (et la fenêtre des succès) refermée.
        .task(id: "\(game.step)-\(game.levelUpToShow == nil)-\(game.achievementCatchUpToShow == nil)") {
            stockTipExpired = false
            guard game.step == game.catalog.tutorialPearls.count else { return }
            try? await Task.sleep(for: .milliseconds(Int(game.tuning.coachTipMs)))
            stockTipExpired = true
        }
        .sheet(isPresented: $showMissions) { MissionsView() }
        .sheet(isPresented: $showSettings) { SettingsView().environment(game).environmentObject(auth) }
        .sheet(isPresented: $showLagoons, onDismiss: {
            if let id = chosenLagoon { game.travel(to: id, reduceMotion: reduceMotion) }
            chosenLagoon = nil
        }) { LagoonSheet { chosenLagoon = $0 }.environment(game) }
        .onChange(of: scenePhase) { _, phase in if phase == .active { game.refresh() } }
        .task {
            // Recharge du stock et changement de jour, même si l'app reste ouverte.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                game.refresh()
            }
        }
    }

    /// La bulle d'accompagnement des premières huîtres ; nil = rien à dire.
    private var coachText: String? {
        // Marée basse, fête de niveau ou fenêtre des succès : le panneau prend la place, la bulle passerait dessous.
        guard game.stage == .playing, !game.cracked, !game.isTideOut(at: Date()), game.levelUpToShow == nil,
              game.achievementCatchUpToShow == nil, game.ecrinCatchUpToShow == nil else { return nil }
        if stockTipExpired && game.step == game.catalog.tutorialPearls.count { return nil }
        // iPhone Duo lancé téléphone ouvert : la première bulle présente le choix (les boutons sont sous l'huître).
        if game.showsDuoChoice && game.step == 0 {
            return String(localized: "Ton iPhone Duo peut ouvrir l’huître avec sa charnière. Comment veux-tu jouer ?")
        }
        return Coach.duringGesture(step: game.step, phase: game.phase, hinge: game.hasHinge, hingeArmed: game.hingeArmed, tuning: game.tuning)
    }

    /// iPhone Duo, charnière pas encore armée : le petit téléphone qui montre qu'il faut le refermer.
    private var showsFoldHint: Bool {
        game.hasHinge && !game.hingeArmed && game.stage == .playing && game.phase == .closed && game.angle == 0 && !game.isTideOut(at: Date())
            && !duoPrompt
    }

    /// iPhone Duo : les boutons « charnière ou pouce » (premier lancement ouvert) ou la relance d'après le tutoriel.
    private var duoPrompt: Bool { game.showsDuoChoice || game.showsDuoTip }

    private var showsGhostHand: Bool {
        game.step == 0 && game.stage == .playing && game.phase == .closed && game.angle == 0 && !game.hasHinge
    }

    /// Le message sous l'huître ; nil = rien à dire.
    private var statusText: String? {
        if game.stage != .playing { return nil }
        if duoPrompt { return nil }
        if game.cracked { return String(localized: "Fêlée…") }
        if game.tooFast { return String(localized: "Trop vite !") }
        if game.inFragileZone { return String(localized: "Zone fragile : doucement") }
        // La bulle d'accompagnement dit déjà quoi faire.
        if coachText != nil { return nil }
        if game.angle == 0 && game.isTideOut(at: Date()) { return nil }
        if game.angle == 0 {
            if game.hasHinge {
                return game.hingeArmed ? String(localized: "Ouvre le téléphone doucement") : String(localized: "Referme le téléphone, puis ouvre-le")
            }
            return String(localized: "Glisse vers le haut pour ouvrir")
        }
        return nil
    }

    /// La ligne d'objectif sous l'huître (audit P1-7) : huître posée, hors tutoriel, sans bulle ni marée basse.
    private var showsObjective: Bool {
        game.stage == .playing && game.angle == 0 && !game.inTutorial && coachText == nil && !game.isTideOut(at: Date())
    }

    /// La mission du jour la plus proche d'être finie (nil : toutes récupérées).
    private var objectiveMission: Mission? {
        showsObjective ? game.player.missions?.nearest : nil
    }

    /// `-StoreShot` au lancement : rien que le lagon et l'huître (visuel plein cadre de la fiche App Store).
    private static let storeShot = ProcessInfo.processInfo.hasFlag("-StoreShot")

    /// Essai 3D : au pouce et sur l'iPhone Duo (huître et bénitier).
    private func shows3D(_ oyster: OysterArt) -> Bool { Oyster3DView.isEnabled }

    private static func viewpoint(_ pose: OysterArt.Pose) -> Oyster3DView.Viewpoint {
        switch pose {
        case .thumb: .thumb
        case .cover: .cover
        case .fold: .fold
        case .foldAcross: .foldAcross
        }
    }

    /// Ce qui passe devant la coquille : reflets du lagon, halo de la révélation, poisson voleur.
    private func drawFront(_ context: inout GraphicsContext, size: CGSize, oyster: OysterArt, date: Date) {
        let layout = OysterArt.layout(size: size, look: oyster.look, pose: oyster.pose)
        LagoonArt(time: reduceMotion ? 0 : oyster.time, focus: layout.focus, style: .of(lagoon: game.player.lagoon)).drawOverlay(&context, size: size)
        oyster.drawRevealEffects(&context, size: size)
        if let fish = thief(at: date, size: size, oyster: oyster, layout: layout) {
            fish.draw(&context, pearl: oyster.pearl, pearlRadius: oyster.pearlRadius(layout.L), glow: oyster.glowColor)
        }
    }

    /// Le poisson voleur, pendant qu'il emporte la perle.
    private func thief(at date: Date, size: CGSize, oyster: OysterArt, layout: OysterArt.Layout) -> ThiefFishArt? {
        guard let elapsed = game.theftElapsedMs(at: date) else { return nil }
        let fish = game.fishThief
        return ThiefFishArt(elapsedMs: elapsed, arriveMs: fish.arriveMs, fleeMs: fish.fleeMs, target: layout.pearlCenter, L: layout.L,
                            size: size, fromLeft: game.shapeSeed % 2 == 0, time: date.timeIntervalSinceReferenceDate, thief: game.lagoon.thief)
    }

    /// Le doigt touche-t-il le poisson ? (Le Core décide s'il est encore temps.)
    private func tryToCatch(at point: CGPoint) {
        let date = Date()
        let oyster = art(at: date)
        let layout = OysterArt.layout(size: sceneSize, look: oyster.look, pose: oyster.pose)
        guard let fish = thief(at: date, size: sceneSize, oyster: oyster, layout: layout) else { return }
        let center = fish.position(at: fish.elapsedMs)
        if hypot(point.x - center.x, point.y - center.y) <= fish.length * 0.5 + layout.L * game.fishThief.hitRadius {
            withAnimation(.spring(duration: 0.45, bounce: 0.35)) { game.catchFish() }
        }
    }

    private func art(at date: Date) -> OysterArt {
        let oyster = game.current
        let look: PearlLook? = if game.find != nil || oyster.pearlId == "empty" { nil }
            else { PearlLook(game.pearl, traits: oyster.traits, catalog: game.catalog) }
        let progress = game.revealProgress(at: date)
        return OysterArt(
            angle: game.stage == .playing ? game.angle : progress.lidAngle,
            pearl: look,
            glowColor: game.glowHex,
            sizeMm: oyster.sizeMm,
            findId: game.find?.id,
            revealTier: game.revealTier,
            cracked: game.cracked,
            trembles: game.trembles && !reduceMotion,
            revealed: game.stage != .playing,
            suspense: progress.suspense,
            flash: progress.flash,
            time: date.timeIntervalSinceReferenceDate,
            look: SkinLook(skinId: game.player.equippedSkin),
            shapeSeed: game.shapeSeed,
            pose: pose,
            pearlTaken: game.pearlTaken(at: date)
        )
    }

    /// Au pouce, l'huître est vue de dessus, charnière en haut. Sur l'iPhone Duo, elle est couchée comme
    /// sur pearl-inc.app : charnière au bord gauche de l'écran extérieur, puis sur le pli de l'écran intérieur.
    private var pose: OysterArt.Pose {
        // Sur le pli, l'huître est à plat (c'est le téléphone qui la soulève) : ouverte au pouce, rien ne bougerait sous le
        // doigt. Elle prend alors la vue de l'iPhone classique, le temps de cette huître.
        let onFold = game.poseFoldX != nil || game.poseFoldY != nil
        guard game.hasHinge || onFold, !(onFold && game.openingByThumb) else { return .thumb }
        if let x = game.poseFoldX { return .fold(x: x) }
        if let y = game.poseFoldY { return .foldAcross(y: y) }
        return .cover
    }
}

/// Sous l'huître : la mission la plus proche, et la garantie (« Perle dorée garantie · encore N »).
private struct ObjectiveLines: View {
    let mission: Mission?
    let guaranteeIn: Int?

    var body: some View {
        VStack(spacing: 4) {
            if let mission {
                if mission.isDone {
                    Text("Mission terminée : \(GameText.mission(mission))")
                } else {
                    Text("\(GameText.mission(mission)) · \(mission.progress) / \(mission.goal)")
                }
            }
            if let guaranteeIn {
                Text("Perle dorée garantie · encore \(guaranteeIn)")
            }
        }
        .font(.footnote.weight(.semibold).monospacedDigit())
        .multilineTextAlignment(.center)
        .foregroundStyle(.white.opacity(0.85))
        .shadow(color: .black.opacity(0.35), radius: 3)
        .accessibilityElement(children: .combine)
    }
}

private struct StatusPill: View {
    let text: String?
    let warning: Bool

    var body: some View {
        Text(text ?? " ")
            .font(.headline)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .glass(Capsule())
            .foregroundStyle(warning ? Color(hex: "#FF5A5F") : .white)
            .opacity(text == nil ? 0 : 1)
    }
}

extension View {
    /// Écran intérieur du Duo : rien sur le pli (docs/duo-gadget.md §5). La vue se centre sur la moitié
    /// droite, celle de la perle. `foldX` : abscisse du pli dans la fenêtre ; nil = toute la largeur.
    func besideFold(_ foldX: Double?) -> some View {
        modifier(BesideFold(foldX: foldX))
    }
}

private struct BesideFold: ViewModifier {
    let foldX: Double?

    func body(content: Content) -> some View {
        if let foldX {
            GeometryReader { proxy in
                let frame = proxy.frame(in: .global)
                let left = min(max(0, foldX - frame.minX), frame.width)
                content
                    .frame(width: max(0, frame.width - left))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
            }
        } else {
            content
        }
    }
}
