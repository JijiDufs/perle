import Foundation
import Observation
import PearlCore
import UIKit

/// Relie le moteur (PearlCore), la source de geste, l'haptique, le son et la sauvegarde.
/// Les règles restent dans PearlCore ; les vues affichent cet état et transmettent les gestes.
@MainActor
@Observable
final class GameModel {
    enum Stage: Equatable {
        /// Le joueur ouvre l'huître.
        case playing
        /// Révélée : suspense avant la carte.
        case suspense
        /// La carte est affichée.
        case card(Reveal)
        /// Un poisson a chipé la perle et s'enfuit avec : le toucher à temps la rend.
        case theft(Reveal)
        /// Il a filé : la perle est perdue.
        case stolen(Reveal)
    }

    /// Les onglets (sur l'iPhone Duo, la charnière ouvre l'huître ou l'écrin selon l'onglet).
    enum Tab: Hashable { case fishing, ecrins, house, collection, shop }

    /// Où en est l'écrin posé.
    enum EcrinStage: Equatable {
        case playing
        case suspense
        case card(JewelCard)
    }

    /// Le catalogue dans la langue de l'app (les textes seulement : les règles sont les mêmes).
    let catalog = Catalog.shared.localized(AppLanguage.code)
    var tuning: Tuning { catalog.tuning }
    var economy: Economy { catalog.economy }

    private(set) var player: PlayerState
    private(set) var stage: Stage = .playing
    private(set) var angle = 0.0
    /// Où en est le geste (bulles d'accompagnement, main fantôme).
    private(set) var phase: OpeningPhase = .closed
    private(set) var cracked = false
    private(set) var inFragileZone = false
    private(set) var tooFast = false
    /// Dernier gain de poussière d'or, pour faire rebondir le compteur.
    private(set) var dustBump = 0
    /// Graine de la forme de l'huître posée (bosses, dentelure, taches) : elle ne change pas
    /// pendant la révélation, seulement quand l'huître suivante arrive.
    private(set) var shapeSeed = 0
    /// L'huître à l'écran. Le Core tire la suivante dès la révélation (invariant 5) : on garde celle qu'on
    /// vient d'ouvrir jusqu'à ce que la carte soit refermée, sinon la perle changerait sous les yeux du joueur.
    private(set) var current: Oyster
    /// Huîtres déjà ouvertes quand l'huître à l'écran a été posée (0 = la toute première) :
    /// c'est elle qui dit où en sont les premières minutes, même pendant la carte.
    private(set) var step = 0
    /// Début de la révélation, angle du couvercle à cet instant, et durée du suspense.
    private(set) var revealStartedAt: Date?
    private(set) var revealAngle = 0.0
    private(set) var suspenseMs = 0.0
    /// Éclair blanc des ★, au moment où la carte arrive.
    private(set) var flashAt: Date?
    /// Début du vol de la perle par le poisson.
    private(set) var theftStartedAt: Date?
    /// La carte affichée est celle d'une perle rattrapée au vol (avec la poussière d'or gagnée).
    private(set) var rescuedDust: Int?
    /// La carte affichée est la première de sa sorte (perle ou trouvaille).
    private(set) var revealIsNew = false
    /// Cette huître a rapporté un écrin (un toutes les `oysterEvery`).
    private(set) var revealEarnedEcrin = false
    /// Réputation montrée par l'anneau de niveau : elle ne bouge qu'à l'arrivée de la carte (pendant le
    /// suspense, l'anneau trahirait la rareté de la perle).
    private(set) var shownReputation = 0
    /// Dernier gain de réputation, pour le « +N » de l'anneau.
    private(set) var reputationGain = 0
    private(set) var reputationBump = 0

    /// L'onglet affiché. En changer désarme la charnière : il faudra refermer le téléphone avant d'ouvrir.
    var tab: Tab = .fishing {
        didSet {
            guard tab != oldValue else { return }
            audio.tap()
            hinge.disarmIfOpen()
            hingeArmed = hinge.armed
            hingeDriving = false
            ecrinHingeDriving = false
        }
    }

    // L'écrin posé (onglet Écrins).
    private(set) var ecrinStage: EcrinStage = .playing
    /// L'écrin à l'écran : gardé pendant la carte (le Core vide l'écrin posé dès qu'il est ouvert).
    private(set) var shownEcrin: PendingEcrin?
    private(set) var ecrinAngle = 0.0
    private(set) var ecrinPhase: OpeningPhase = .closed
    /// Proximité de l'angle d'éclat (0…1), progression de l'éclat parfait (0…1), éclat parfait obtenu.
    private(set) var glintCloseness = 0.0
    private(set) var glintHold = 0.0
    private(set) var glintPerfect = false
    /// La variante rare vient d'apparaître : le bijou se transforme sous les yeux du joueur.
    private(set) var variantRevealed = false
    private(set) var perfectAt: Date?
    private(set) var ecrinRevealStartedAt: Date?
    private(set) var ecrinSuspenseMs = 0.0
    /// Couleur du cuir de l'écrin posé (`EcrinArt.leathers`).
    private(set) var leather = 0
    /// Premier écrin du joueur : guidé (bulle, jauge d'éclat).
    private(set) var firstEcrin = false
    /// La carte affichée est le premier bijou de sa rareté.
    private(set) var ecrinIsNew = false

    /// Achats intégrés et pub récompensée (plateforme).
    let store = Store()
    let ads = RewardedAds()
    /// La partie sauvegardée sur le compte du joueur.
    let cloud = CloudSave(user: CloudSave.signedInUser)

    @ObservationIgnored private var engine: OpeningEngine
    @ObservationIgnored private let thumb = ThumbSource()
    /// iPhone Duo : la charnière, et si c'est elle qui ouvre l'huître posée (le pouce attend alors son tour).
    @ObservationIgnored private var hinge: HingeTracker
    @ObservationIgnored private var hingeDriving = false
    /// L'iPhone a une charnière (Duo), que le joueur s'en serve ou non.
    private(set) var hingeDevice = false
    /// La charnière ouvre les huîtres et les écrins : messages « ouvre / referme le téléphone ». Faux sur un Duo
    /// quand le joueur a choisi le pouce (la charnière ne pilote alors plus rien : pas de perle fêlée en rouvrant
    /// son téléphone).
    var hasHinge: Bool { hingeDevice && hingePlay }
    /// Réglage « Jouer avec la charnière » (iPhone Duo), choisi au premier lancement téléphone ouvert.
    private(set) var hingePlay = UserDefaults.standard.object(forKey: GameModel.hingePlayKey) as? Bool ?? true
    /// Le joueur a choisi (boutons, réglage, ou son premier geste) ; la relance de l'après-tutoriel est passée.
    private(set) var duoChoiceMade = UserDefaults.standard.bool(forKey: GameModel.duoChoiceKey)
    private(set) var duoTipDone = UserDefaults.standard.bool(forKey: GameModel.duoTipKey)
    /// Le téléphone est ouvert (écran intérieur).
    private(set) var hingeOpen = false
    private static let hingePlayKey = "pearlinc.duo.hingePlay", duoChoiceKey = "pearlinc.duo.choiceMade", duoTipKey = "pearlinc.duo.tipDone"
    /// La charnière peut ouvrir l'huître (téléphone refermé depuis son arrivée).
    private(set) var hingeArmed = false
    /// iPhone Duo, écran intérieur tenu en portrait : abscisse du pli (points, dans la fenêtre) ; nil sinon.
    private(set) var foldX: Double?
    /// iPhone Duo, écran intérieur tenu en paysage : ordonnée du pli horizontal ; nil sinon.
    private(set) var foldY: Double?
    @ObservationIgnored private let haptics = Haptics()
    /// Musique d'ambiance et effets sonores (aux mêmes moments que l'haptique).
    @ObservationIgnored let audio = Audio(settings: Catalog.shared.audio)
    @ObservationIgnored private let rng: Rng = systemRng()
    /// Le poisson voleur a son propre tirage (le tirage des huîtres reste celui de la webapp).
    /// Outil de test (`-AlwaysFishThief`, Debug) : il vole toutes les perles qu'il peut.
    @ObservationIgnored private let thiefRng: Rng = {
        #if DEBUG
        if ProcessInfo.processInfo.hasFlag("-AlwaysFishThief") { return { 0 } }
        #endif
        return systemRng()
    }()
    @ObservationIgnored private var lastTickDistance = 0.0
    @ObservationIgnored private var glint: GlintEngine?
    @ObservationIgnored private let ecrinThumb = ThumbSource()
    @ObservationIgnored private var ecrinHingeDriving = false
    @ObservationIgnored private var glintTicker: Task<Void, Never>?
    @ObservationIgnored private var ecrinLastTick = 0.0

    init() {
        let catalog = Catalog.shared
        var saved = Storage.load(cloud.user) ?? PlayerState.new(systemRng(), catalog.tuning, now: Clock.nowMs)
        // App fermée pendant la fuite du poisson : on rend la perle, sans bonus.
        saved.returnStolenPearl()
        player = saved
        shownReputation = saved.reputation
        audio.setLagoon(saved.lagoon)
        current = saved.oyster
        step = saved.oystersOpened
        engine = OpeningEngine(tuning: catalog.tuning, crackProtected: catalog.isCrackProtected(oystersOpened: saved.oystersOpened))
        hinge = HingeTracker(tuning: catalog.tuning)
        thumb.onSample = { [weak self] sample, distance in self?.handle(sample, distance: distance) }
        thumb.onRelease = { [weak self] in self?.handleRelease() }
        ecrinThumb.onSample = { [weak self] sample, distance in self?.handleEcrin(sample, distance: distance) }
        ecrinThumb.onRelease = { [weak self] in self?.handleEcrinRelease() }
        shapeSeed = player.nextSerial
        // Le calendrier ne s'ouvre pas tout seul le jour de la toute première séance, même si l'app est relancée.
        if saved.isInTutorial() { calendarOffered() }
        refresh()
        store.onDeliver = { [weak self] productId in self?.deliver(productId) }
        cloud.onDownload = { [weak self] player in self?.start(player) }
        store.start(productIds: catalog.economy.consumables.map(\.id) + catalog.economy.skins.compactMap(\.productId))
    }

    // MARK: - Ce que voit le joueur

    /// La perle (ou l'huître vide) de l'huître en cours.
    var pearl: PearlType { catalog.pearl(current.pearlId) }
    /// La trouvaille cachée, s'il y en a une.
    var find: FindType? { current.findId.map { catalog.find($0) } }
    /// Couleur de la lumière qui filtre : celle de la perle ou de la trouvaille ; nil = reste noire.
    var glowHex: String? { find?.glow ?? pearl.glow }
    var trembles: Bool { find.map { $0.tier >= 4 } ?? pearl.trembles }
    var revealTier: Int { find.map { min(3, $0.tier - 1) } ?? pearl.revealTier }
    var equippedSkin: AppSkin { economy.skin(player.equippedSkin) ?? economy.skins[0] }
    /// Avec VoiceOver ou « Réduire les animations », le poisson fuit plus lentement (temps imposé).
    var fishThief: FishThief {
        UIAccessibility.isVoiceOverRunning || UIAccessibility.isReduceMotionEnabled ? economy.fishThief.assisted : economy.fishThief
    }

    /// Millisecondes depuis que le poisson a chipé la perle ; nil s'il n'y a pas de vol en cours.
    func theftElapsedMs(at date: Date) -> Double? {
        guard case .theft = stage, let start = theftStartedAt else { return nil }
        return date.timeIntervalSince(start) * 1000
    }

    /// La perle n'est plus dans l'huître : le poisson l'a dans la bouche, ou il a filé avec.
    func pearlTaken(at date: Date) -> Bool {
        if case .stolen = stage { return true }
        return theftElapsedMs(at: date).map { $0 >= fishThief.arriveMs } ?? false
    }

    /// Premières minutes : l'huître à l'écran est une de celles du tutoriel. Les fonctions
    /// (onglets, missions, compteurs) n'apparaissent qu'après (cahier §15 : une à une).
    var inTutorial: Bool { catalog.isInTutorial(oystersOpened: step) }

    /// On peut ouvrir l'huître posée : celles du tutoriel sont offertes, les autres coûtent une huître du stock.
    private var canOpen: Bool {
        guard voyage == nil else { return false }
        return inTutorial || player.oystersAvailable(now: Clock.nowMs, tuning: tuning) > 0
    }

    func oystersAvailable(at date: Date) -> Int {
        player.oystersAvailable(now: date.timeIntervalSince1970 * 1000, tuning: tuning)
    }

    /// Secondes avant la prochaine huître, nil si le stock est plein.
    func nextOysterIn(at date: Date) -> TimeInterval? {
        nextRefillIn(player.stock, now: date.timeIntervalSince1970 * 1000, tuning).map { $0 / 1000 }
    }

    var levelProgress: LevelProgress { catalog.levelProgress(reputation: shownReputation) }

    /// Le calendrier de connexion est ouvert : il passe avant les autres fenêtres (une seule à la fois).
    var showingCalendar = false

    /// Moment calme : huître posée, fermée, hors du tutoriel (jamais pendant la révélation, la carte ni le calendrier).
    private var isCalm: Bool { stage == .playing && phase == .closed && angle == 0 && !inTutorial && !showingCalendar && voyage == nil }

    /// Version plus récente sur l'App Store, lue au lancement ; « Plus tard » l'oublie jusqu'au lancement suivant.
    var availableUpdate: String?
    /// La fenêtre « Mise à jour disponible », au moment calme, après la fête de niveau et les rattrapages.
    var updateToShow: String? {
        isCalm && player.levelUp == nil && player.achievementCatchUp == nil && player.ecrinCatchUp == nil ? availableUpdate : nil
    }

    /// La montée de niveau à fêter, seulement à un moment calme.
    var levelUpToShow: LevelUp? {
        isCalm ? player.levelUp : nil
    }

    /// Partie d'avant les succès : la fenêtre « tu as déjà N succès », au moment calme, après la fête de niveau.
    var achievementCatchUpToShow: AchievementCatchUp? {
        isCalm && player.levelUp == nil ? player.achievementCatchUp : nil
    }

    /// Le succès dont la bannière attend, au moment calme, après les fenêtres de niveau et de rattrapage.
    var achievementToShow: Achievement? {
        guard isCalm, player.levelUp == nil, player.achievementCatchUp == nil, player.ecrinCatchUp == nil else { return nil }
        return player.unseenAchievements.first.flatMap { catalog.achievement($0) }
    }

    /// Une bannière de succès (ou la fenêtre de rattrapage) arrive : haptique et son de récompense.
    func celebrateAchievement() {
        haptics.reveal(tier: 1)
        audio.reward()
    }

    func acknowledgeAchievement(_ id: String) {
        player.acknowledgeAchievement(id)
        save()
    }

    func acknowledgeAchievementCatchUp() {
        guard player.achievementCatchUp != nil else { return }
        player.acknowledgeAchievementCatchUp()
        save()
        audio.tap()
    }

    /// Porte le titre d'un succès obtenu (nil : aucun).
    func wearTitle(_ achievementId: String?) {
        player.wearTitle(achievementId, catalog: catalog)
        save()
        haptics.tick()
    }

    /// La fête commence : haptique et son de récompense.
    func celebrateLevelUp() {
        haptics.reveal(tier: 2)
        audio.reward()
    }

    /// La montée de niveau a été fêtée (bouton, ou sur le Duo : ouvrir le téléphone).
    func acknowledgeLevelUp() {
        guard let levelUp = player.levelUp else { return }
        Analytics.send(.level, ["level": String(levelUp.to), "retroactive": String(levelUp.retroactive)])
        player.acknowledgeLevelUp()
        save()
        audio.tap()
    }

    /// Le stock est vide : la marée remonte.
    func isTideOut(at date: Date) -> Bool {
        stage == .playing && engine.phase == .closed && !inTutorial && oystersAvailable(at: date) == 0
    }

    // MARK: - Temps qui passe

    /// Recharge le stock et renouvelle les missions (au lancement, au retour dans l'app, chaque minute).
    func refresh() {
        Reviews.noteDay(Clock.dayKey())
        player.refresh(now: Clock.nowMs, day: Clock.dayKey(), tuning: tuning)
        save()
    }

    /// En quittant l'app : la notification « tes huîtres sont revenues » pour quand le stock sera plein
    /// (jamais pendant le tutoriel, où les huîtres sont offertes).
    func scheduleRefillNotification() {
        let fullIn = inTutorial ? nil : fullStockIn(player.stock, now: Clock.nowMs, tuning).map { $0 / 1000 }
        Notifications.scheduleRefill(in: fullIn, stockMax: tuning.oysterStockMax)
    }

    // MARK: - Gestes

    func drag(translation: Double) {
        guard stage == .playing, !hingeDriving else { return }
        if engine.phase == .closed {
            guard canOpen else { return }
            haptics.prepare()
        }
        thumb.drag(translation: translation, tuning: tuning)
    }

    func endDrag() {
        guard stage == .playing, !hingeDriving else { return }
        thumb.end(tuning: tuning, autoOpenFrom: engine.phase == .opening ? tuning.autoOpenFromAngle : nil)
    }

    /// iPhone Duo : nouvel angle de la charnière en degrés (nil = pas de charnière).
    /// Ouvrir le téléphone ouvre l'huître ; le refermer passe à la suivante (docs/duo-gadget.md §7).
    func hingeChanged(degrees: Double?) {
        guard let degrees else { hingeDevice = false; return }
        hingeDevice = true
        let action = hinge.update(degrees: degrees)
        hingeArmed = hinge.armed
        hingeOpen = !hinge.isClosed
        // Le joueur a choisi le pouce : la charnière ne pilote plus rien.
        guard hingePlay else { return }
        // L'atelier est ouvert par-dessus la Maison : la charnière y pilote la presse, rien d'autre.
        if atelierShown { return atelierHingeChanged(action) }
        if tab == .ecrins { return ecrinHingeChanged(action) }
        // Maison, Collection, Boutique : l'huître n'est pas à l'écran, la charnière ne l'ouvre pas et ne passe pas à la suivante.
        guard tab == .fishing else { return }
        switch action {
        case .none:
            break
        case .closed:
            if stage.showsResult {
                nextOyster()
            } else if stage == .playing, engine.phase == .resisting {
                handleRelease()
            }
            // Refermé pendant l'ouverture : la charnière garde la main, rouvrir reprend l'huître.
            if engine.phase != .opening { hingeDriving = false }
        case .sample(let angle):
            guard stage == .playing, thumb.distance == 0 || hingeDriving else { return }
            // La fête (ou la fenêtre des succès) s'est affichée téléphone fermé : l'ouvrir la referme, et ouvre l'huître.
            // Une seule fenêtre à la fois : la suivante attend le prochain moment calme.
            if levelUpToShow != nil { acknowledgeLevelUp() } else if achievementCatchUpToShow != nil { acknowledgeAchievementCatchUp() }
            else if ecrinCatchUpToShow != nil { acknowledgeEcrinCatchUp() }
            if engine.phase == .closed {
                guard canOpen else { return }
                haptics.prepare()
            }
            hingeDriving = true
            // Premier lancement : il a refermé puis rouvert son téléphone sans toucher aux boutons, ce geste vaut choix.
            if !duoChoiceMade { chooseDuoPlay(hinge: true) }
            // Tics de résistance espacés comme au pouce : l'angle est ramené à la course équivalente.
            let distance = angle / tuning.popAngle * tuning.resistanceDistance
            handle(OpeningSample(angle: angle, time: ThumbSource.now), distance: distance)
        }
    }

    /// Le pli de l'écran intérieur a bougé (on est passé d'un écran à l'autre).
    func foldChanged(x: Double?, y: Double? = nil) {
        foldX = x
        foldY = y
    }

    /// Le pli où poser l'huître et l'écrin : aucun quand le joueur d'un Duo a choisi le pouce (il retrouve la vue de
    /// l'iPhone classique, le couvercle se lève sous son pouce). Textes et fenêtres gardent `foldX` pour rester à côté du pli.
    var poseFoldX: Double? { hingeDevice && !hingePlay ? nil : foldX }
    var poseFoldY: Double? { hingeDevice && !hingePlay ? nil : foldY }
    /// iPhone Duo : l'huître posée s'ouvre (ou s'est ouverte) au pouce, pas à la charnière.
    var openingByThumb: Bool { hingeDevice && angle > 0 && !hingeDriving }

    // MARK: - iPhone Duo : charnière ou pouce

    /// Le joueur choisit comment ouvrir ses huîtres : boutons du premier lancement ouvert, réglage, ou son premier geste.
    func chooseDuoPlay(hinge: Bool) {
        hingePlay = hinge
        duoChoiceMade = true
        hingeDriving = false
        ecrinHingeDriving = false
        UserDefaults.standard.set(hinge, forKey: Self.hingePlayKey)
        UserDefaults.standard.set(true, forKey: Self.duoChoiceKey)
        // La relance ne sert qu'à qui a choisi le pouce pendant le tutoriel : ailleurs, on ne repose pas la question.
        if hinge || !inTutorial { endDuoTip() }
    }

    /// La relance « ton Duo peut ouvrir l'huître avec sa charnière » ne se montre qu'une fois.
    func endDuoTip() {
        duoTipDone = true
        UserDefaults.standard.set(true, forKey: Self.duoTipKey)
    }

    /// Huître posée, téléphone ouvert, rien d'autre à l'écran : le moment de parler de la charnière.
    private var duoPromptMoment: Bool {
        hingeDevice && hingeOpen && tab == .fishing && stage == .playing && phase == .closed && angle == 0
            && !isTideOut(at: Date()) && levelUpToShow == nil && achievementCatchUpToShow == nil && ecrinCatchUpToShow == nil
    }
    /// Premier lancement téléphone ouvert : proposer la charnière ou le pouce (sans bloquer : les deux gestes marchent).
    var showsDuoChoice: Bool { duoPromptMoment && !duoChoiceMade && !hingeArmed }
    /// Une seule relance, après le tutoriel, pour qui joue au pouce.
    var showsDuoTip: Bool { duoPromptMoment && duoChoiceMade && !hingePlay && !duoTipDone && !inTutorial }

    /// VoiceOver : ouverture lente et régulière, sans fêlure.
    func openForAccessibility() {
        guard stage == .playing, canOpen else { return }
        thumb.openSlowly(tuning: tuning, durationMs: 2600)
    }

    /// Toucher le poisson pendant qu'il s'enfuit : la perle revient (avec un peu de poussière d'or).
    func catchFish() {
        guard case .theft(let reveal) = stage, let elapsed = theftElapsedMs(at: Date()), fishThief.canCatch(elapsedMs: elapsed) else { return }
        let gained = player.catchThief()
        Analytics.send(.fish, ["caught": "true", "rarity": pearl.rarity])
        showReputation()
        rescuedDust = gained
        if gained > 0 { dustBump += 1 }
        save()
        haptics.reveal(tier: 1)
        audio.reveal(.pearl, tier: 1)
        theftStartedAt = nil
        stage = .card(reveal)
    }

    // MARK: - Les lagons (docs/lagons.md)

    /// Le lagon où l'on pêche.
    var lagoon: PearlCore.Lagoon { catalog.lagoon(player.lagoon) }

    /// Le passage d'un lagon à l'autre : une gerbe de bulles (la première fois, la traversée en barque).
    struct Voyage: Equatable {
        let to: String
        let boat: Bool
        let startedAt: Date
        let ms: Double
    }
    private(set) var voyage: Voyage?

    /// On change de lagon entre deux huîtres : huître posée et fermée, hors tutoriel, sans fenêtre ouverte.
    var canTravel: Bool {
        stage == .playing && phase == .closed && angle == 0 && thumb.distance == 0 && !inTutorial && voyage == nil && !hingeDriving
    }

    /// Part pêcher dans un autre lagon. Le décor et l'huître changent quand les bulles couvrent l'écran (à mi-chemin).
    func travel(to id: String, reduceMotion: Bool) {
        guard canTravel, id != player.lagoon, player.isLagoonOpen(id, catalog: catalog) else { return }
        let boat = player.isFirstVisit(id) && !reduceMotion
        let ms = boat ? economy.lagoons.firstVoyageMs : economy.lagoons.bubblesMs
        // Comme un changement d'onglet : sur le Duo, il faudra refermer le téléphone avant d'ouvrir.
        hinge.disarmIfOpen()
        hingeArmed = hinge.armed
        voyage = Voyage(to: id, boat: boat, startedAt: Date(), ms: ms)
        audio.lid()
        Analytics.send(.lagoon, ["lagoon": id, "boat": String(boat)])
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(Int(ms / 2)))
            self?.arrive(at: id)
            try? await Task.sleep(for: .milliseconds(Int(ms / 2)))
            self?.voyage = nil
        }
    }

    /// Un lagon ouvert où l'on n'est jamais allé (la lettre de la barque y mène).
    var lagoonToDiscover: PearlCore.Lagoon? {
        catalog.lagoons.first { $0.id != catalog.homeLagoon.id && player.isLagoonOpen($0.id, catalog: catalog) && player.isFirstVisit($0.id) }
    }

    /// Depuis la lettre de Rose : retour à la Pêche, puis la traversée (le temps que l'onglet change).
    func sail(to id: String, reduceMotion: Bool) {
        tab = .fishing
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(450))
            self?.travel(to: id, reduceMotion: reduceMotion)
        }
    }

    private func arrive(at id: String) {
        guard player.travel(to: id, rng: rng, tuning: tuning, catalog: catalog) else { return }
        current = player.oyster
        shapeSeed = player.nextSerial
        audio.setLagoon(id)
        haptics.softPop()
        save()
    }

    /// Toucher la carte (sur le Duo : refermer le téléphone) : huître suivante.
    func nextOyster() {
        guard stage.showsResult else { return }
        // Demande d'avis : seulement après une belle prise (perle ★ ou mieux, ou une sorte nouvelle), hors tutoriel,
        // sans fêlure ni vol (une perle perdue n'a pas de carte).
        var happyCatch = false
        if case .card(let reveal) = stage, !inTutorial, !cracked {
            switch reveal {
            case .pearl(let card): happyCatch = revealIsNew || catalog.tier(of: card.pearlId) >= catalog.economy.review.minPearlTier
            case .find: happyCatch = revealIsNew
            case .empty: break
            }
        }
        step = player.oystersOpened
        engine = OpeningEngine(tuning: tuning, crackProtected: catalog.isCrackProtected(oystersOpened: step))
        thumb.reset()
        hinge.disarmIfOpen()
        hingeArmed = hinge.armed
        hingeDriving = false
        lastTickDistance = 0
        angle = 0
        phase = .closed
        cracked = false
        inFragileZone = false
        tooFast = false
        shapeSeed = player.nextSerial
        current = player.oyster
        revealStartedAt = nil
        flashAt = nil
        theftStartedAt = nil
        rescuedDust = nil
        revealIsNew = false
        revealEarnedEcrin = false
        stage = .playing
        // … et au calme : pas à marée basse, ni par-dessus une fête de niveau ou une fenêtre de rattrapage.
        let calm = !isTideOut(at: Date()) && levelUpToShow == nil && achievementCatchUpToShow == nil && ecrinCatchUpToShow == nil
        Reviews.cardClosed(happy: happyCatch && calm, oystersOpened: player.oystersOpened, rules: catalog.economy.review, now: Clock.nowMs)
    }

    /// Avancée du suspense (0 → 1) et angle du couvercle, qui finit de s'ouvrir en douceur après la révélation.
    func revealProgress(at date: Date) -> (suspense: Double, lidAngle: Double, flash: Double) {
        guard let start = revealStartedAt else { return (0, angle, 0) }
        let elapsed = date.timeIntervalSince(start) * 1000
        let suspense = smoothstep(0, max(suspenseMs, 1), elapsed)
        let lid = revealAngle + (180 - revealAngle) * smoothstep(0, tuning.revealLidSettleMs, elapsed)
        let flash = flashAt.map { 1 - smoothstep(0, tuning.revealFlashMs, date.timeIntervalSince($0) * 1000) } ?? 0
        return (suspense, lid, flash)
    }

    // MARK: - Comptoir, boutique, missions

    func sell(_ card: PearlCard) {
        if let gained = player.sell(serial: card.serial) { gainedDust(gained); showReputation() }
    }

    func toggleFavorite(_ card: PearlCard) {
        player.toggleFavorite(serial: card.serial)
        haptics.tick()
        save()
    }

    func sellAllDuplicates() {
        gainedDust(player.sellAllDuplicates())
        showReputation()
    }

    func buyOyster() {
        if player.buyOyster() { haptics.pop(); audio.purchase(); save() }
    }

    func buySkin(_ skinId: String) {
        if player.buySkin(skinId) { _ = player.equip(skinId); haptics.reveal(tier: 2); audio.purchase(); save() }
    }

    func equip(_ skinId: String) {
        if player.equip(skinId) { haptics.tick(); audio.tap(); save() }
    }

    // MARK: - Compte

    /// Un autre compte se connecte (ou la déconnexion) : on reprend sa partie sur cet iPhone, puis celle de son compte.
    func useAccount(_ user: UUID?) {
        guard user != cloud.user else { return }
        cloud.switchUser(user)
        start(Storage.load(user) ?? PlayerState.new(rng, tuning, now: Clock.nowMs))
        Task {
            await cloud.sync()
            await checkSignupGift()
        }
    }

    /// La coquille des inscrits vient d'être donnée : fenêtre « Merci d'avoir été là dès le début ».
    var signupThanks = false

    /// Inscrit avant la sortie (même e-mail que l'inscription) : la coquille Première marée, une seule fois.
    func checkSignupGift() async {
        guard let skin = economy.skins.first(where: { $0.grant == "signup" }), !player.ownedSkins.contains(skin.id),
              let user = cloud.user, await Backend.isEarlySignup(),
              cloud.user == user, !player.ownedSkins.contains(skin.id) else { return }
        player.grantSkin(skin.id)
        save()
        signupThanks = true
    }

    /// Après un conflit : reprendre la partie mise de côté.
    func swapSetAside() { cloud.swapSetAside(current: player) }

    /// Efface la partie sur cet iPhone (après la suppression du compte) : on repart d'une partie neuve.
    /// Les skins achetés reviennent tout seuls (droits relus auprès d'Apple).
    func eraseLocalGame() {
        Storage.erase(cloud.user)
        cloud.switchUser(nil)
        start(PlayerState.new(rng, tuning, now: Clock.nowMs))
        store.refreshEntitlements()
    }

    /// Remplace la partie à l'écran (compte supprimé, autre compte, partie récupérée du compte).
    private func start(_ newPlayer: PlayerState) {
        player = newPlayer
        // App fermée pendant la fuite du poisson : on rend la perle.
        _ = player.resolveTheft(caught: true)
        audio.setLagoon(player.lagoon)
        shownReputation = player.reputation
        if player.isInTutorial() { calendarOffered() }
        step = player.oystersOpened
        engine = OpeningEngine(tuning: tuning, crackProtected: catalog.isCrackProtected(oystersOpened: player.oystersOpened))
        thumb.reset()
        hingeDriving = false
        lastTickDistance = 0
        angle = 0
        phase = .closed
        cracked = false
        inFragileZone = false
        tooFast = false
        current = player.oyster
        shapeSeed = player.nextSerial
        revealStartedAt = nil
        flashAt = nil
        theftStartedAt = nil
        rescuedDust = nil
        revealIsNew = false
        revealEarnedEcrin = false
        stage = .playing
        ecrinStage = .playing
        glint = nil
        shownEcrin = nil
        tab = .fishing
        refresh()
    }

    // MARK: - Pub récompensée

    func adRewardsLeft(at date: Date = Date()) -> Int {
        player.adRewardsLeft(day: Clock.dayKey(date))
    }

    /// Regarder une pub jusqu'au bout : des huîtres en plus (limite par jour dans le Core).
    func watchAd() {
        guard adRewardsLeft() > 0 else { return }
        // La pub a son propre son : la musique se tait pendant qu'elle passe.
        audio.setAdShowing(true)
        ads.show { [weak self] rewarded in
            self?.audio.setAdShowing(false)
            guard let self, rewarded, self.player.claimAdReward(day: Clock.dayKey()) != nil else { return }
            Analytics.send(.ad)
            self.haptics.reveal(tier: 1)
            self.audio.reward()
            self.save()
        }
    }

    // MARK: - Achats intégrés

    /// Acheter un produit de la boutique Apple ; un skin acheté est équipé tout de suite.
    func purchase(_ productId: String) {
        Task {
            guard await store.purchase(productId) else { return }
            if let skin = economy.skins.first(where: { $0.productId == productId }) { equip(skin.id) }
        }
    }

    func restorePurchases() {
        Task { await store.restore() }
    }

    /// Un achat validé par StoreKit : le Core décide de ce qu'il donne.
    private func deliver(_ productId: String) {
        Analytics.send(.purchase, ["product": productId])
        if let product = economy.consumables.first(where: { $0.id == productId }) {
            player.grant(product)
            if product.dust > 0 { dustBump += 1 }
            if product.ecrins > 0 && tab == .ecrins { prepareEcrin() }
            haptics.reveal(tier: 2)
            audio.purchase()
            save()
        } else if let skin = economy.skins.first(where: { $0.productId == productId }), !player.ownedSkins.contains(skin.id) {
            player.grantSkin(skin.id)
            save()
        }
    }

    // MARK: - Calendrier de connexion

    var canClaimDaily: Bool { player.canClaimDaily(day: Clock.dayKey()) }

    /// Au lancement ou au retour dans l'app : ouvrir le calendrier tout seul, une seule fois par jour
    /// (même si on le referme sans récupérer : il reste dans les missions du jour).
    var shouldOfferCalendar: Bool {
        canClaimDaily && UserDefaults.standard.string(forKey: Self.calendarOfferedKey) != Clock.dayKey()
    }

    /// Le calendrier vient de s'ouvrir tout seul aujourd'hui.
    func calendarOffered() {
        UserDefaults.standard.set(Clock.dayKey(), forKey: Self.calendarOfferedKey)
    }

    private static let calendarOfferedKey = "pearlinc.calendar.offeredDay"

    func claimDaily() {
        guard let reward = player.claimDaily(day: Clock.dayKey()) else { return }
        Analytics.send(.calendar, ["streak": String(player.login.streak)])
        if reward.dust > 0 { dustBump += 1 }
        showReputation()
        haptics.reveal(tier: 1)
        audio.reward()
        save()
    }

    func claimMission(at index: Int) {
        let kind = player.missions.flatMap { $0.missions.indices.contains(index) ? $0.missions[index].kind : nil }
        guard let gained = player.claimMission(at: index) else { return }
        Analytics.send(.mission, ["kind": kind?.rawValue ?? ""])
        gainedDust(gained)
        showReputation()
    }

    func recordShare() {
        player.recordShare()
        save()
    }

    private func gainedDust(_ amount: Int) {
        guard amount > 0 else { return }
        dustBump += 1
        haptics.tick()
        audio.dust()
        save()
    }

    private func save() { cloud.save(player) }

    /// L'anneau rattrape la réputation du joueur, avec un « +N ».
    private func showReputation() {
        let gain = player.reputation - shownReputation
        shownReputation = player.reputation
        guard gain > 0 else { return }
        reputationGain = gain
        reputationBump += 1
    }

    // MARK: - La Maison

    /// L'onglet Maison s'ouvre après le tutoriel (cahier §15 : les fonctions arrivent une à une).
    var houseUnlocked: Bool { !inTutorial }

    /// Lettres de Rose arrivées. Le niveau est celui de l'anneau : une lettre n'arrive qu'avec la carte qui la fait
    /// gagner (pendant le suspense, la pastille trahirait la rareté de la perle).
    var availableLetters: [Chapter] {
        houseUnlocked ? player.availableChapters(catalog: catalog).filter { $0.level <= levelProgress.level } : []
    }

    /// Lettres à lire (pastille de l'onglet).
    var lettersToRead: Int { availableLetters.filter { !isRead($0) }.count }

    func isRead(_ chapter: Chapter) -> Bool { player.chaptersRead.contains(chapter.id) }

    /// La prochaine lettre de Rose (son niveau donne un horizon) ; nil après la dernière.
    var nextLetter: Chapter? { catalog.chapters.first { chapter in !availableLetters.contains { $0.id == chapter.id } } }

    /// Lettres arrivées pendant une montée de niveau et pas encore lues (rappel dans la fête ; une fête rétroactive peut
    /// attendre alors que des lettres ont déjà été lues).
    func lettersArrived(in levelUp: LevelUp) -> Int {
        houseUnlocked ? catalog.chapters.filter { $0.level > levelUp.from && $0.level <= levelUp.to && !isRead($0) }.count : 0
    }

    /// Ce que montre la Maison : les éléments restaurés, l'étape du rang, la plus belle perle en vitrine.
    var houseLook: HouseLook {
        // La création que le joueur a mise en vitrine ; sinon sa plus belle perle.
        if let creation = player.showcasedCreation, let pearl = creation.pearls.first {
            return HouseLook(restored: player.restoredFeatures(catalog: catalog), stage: houseStage,
                             showcaseHex: catalog.pearl(pearl.pearlId).color, showcaseMetalHex: catalog.metal(creation.metal)?.color)
        }
        let best = player.pearlCards.max { ($0.value, -$0.serial) < ($1.value, -$1.serial) }
        return HouseLook(restored: player.restoredFeatures(catalog: catalog), stage: houseStage,
                         showcaseHex: best.map { catalog.pearl($0.pearlId).color })
    }

    var houseStage: Int { catalog.houseStage(level: levelProgress.level) }

    /// Lit une lettre arrivée : elle restaure son élément et rapporte sa récompense (une fois). Rend la poussière gagnée.
    @discardableResult
    func readLetter(_ id: String) -> Int? {
        guard availableLetters.contains(where: { $0.id == id }), let dust = player.readChapter(id, catalog: catalog) else { return nil }
        gainedDust(dust)
        showReputation()
        haptics.reveal(tier: 1)
        audio.reward()
        return dust
    }

    // MARK: - L'Atelier

    /// L'atelier s'ouvre en lisant la lettre de l'établi : avant, la pièce dort et rien n'y mène.
    var atelierOpen: Bool { houseUnlocked && player.isAtelierOpen(catalog: catalog) }
    /// Les pages du carnet déjà retrouvées.
    var recipes: [Recipe] { houseUnlocked ? player.availableRecipes(catalog: catalog) : [] }
    var nextRecipeLevel: Int? { player.nextRecipeLevel(catalog: catalog) }
    /// L'écran de l'atelier est ouvert : sur le Duo, la charnière y pilote la presse.
    var atelierShown = false {
        didSet { if !atelierShown { cancelPress(); hingeCrafted = nil } }
    }
    /// iPhone Duo : le joueur a confirmé « Prêt » ; refermer le téléphone avant cet instant fusionne.
    private(set) var pressReadyUntil: Date?
    /// La création que la charnière vient de sertir, téléphone fermé : montrée quand il se rouvre.
    private(set) var hingeCrafted: CraftedCard?
    @ObservationIgnored private var press = AtelierPress()
    @ObservationIgnored private var pressOrder: (recipe: Recipe, serials: [Int])?

    func craftCandidates(for recipe: Recipe) -> [CraftCandidate] { player.craftCandidates(for: recipe, catalog: catalog) }
    func craftPreview(_ recipe: Recipe, serials: [Int]) -> CraftPreview? { player.craftPreview(recipe, serials: serials, catalog: catalog) }
    func craftBlocker(_ recipe: Recipe, serials: [Int]) -> CraftBlocker? { player.craftBlocker(recipe, serials: serials, catalog: catalog) }

    /// Fusionne (bouton « Fusionner », action VoiceOver, ou presse du Duo) : le Core consomme les perles et la monture
    /// et rend la carte ; nil si quelque chose l'empêche (rien n'est alors consommé).
    @discardableResult
    func craft(_ recipe: Recipe, serials: [Int]) -> CraftedCard? {
        guard let card = player.craft(recipe.id, serials: serials, now: Clock.nowMs, catalog: catalog) else { return nil }
        save()
        showReputation()
        Analytics.send(.craft, ["recipe": recipe.id, "stars": String(card.stars), "hinge": String(hasHinge)])
        return card
    }

    /// iPhone Duo : le joueur a confirmé « Prêt » (tous les emplacements remplis, rappel de ce qui sera consommé).
    /// Refermer le téléphone dans les `readySeconds` fusionne ; passé ce délai, ou hors de l'écran, plus rien.
    func armPress(_ recipe: Recipe, serials: [Int]) {
        guard hasHinge, craftBlocker(recipe, serials: serials) == nil else { return }
        let seconds = catalog.atelier.readySeconds
        press.arm(now: Clock.nowMs, seconds: seconds)
        pressOrder = (recipe, serials)
        pressReadyUntil = Date().addingTimeInterval(seconds)
        haptics.prepare()
        audio.tap()
    }

    func cancelPress() {
        press.disarm()
        pressOrder = nil
        pressReadyUntil = nil
    }

    /// La création sertie à la charnière a été montrée.
    func acknowledgeHingeCraft() { hingeCrafted = nil }

    private func atelierHingeChanged(_ action: HingeAction) {
        guard case .closed = action else { return }
        let order = pressOrder
        let fuse = press.closed(now: Clock.nowMs)
        cancelPress()
        guard fuse, let order, let card = craft(order.recipe, serials: order.serials) else { return }
        hingeCrafted = card
        // Téléphone fermé, écran caché : la fusion se sent et s'entend.
        feel(.fuse)
    }

    /// La création mise en avant dans la vitrine de la Maison (nil : la plus belle perle, comme avant).
    var showcasedCreation: CraftedCard? { player.showcasedCreation }
    func showcase(creation serial: Int?) {
        player.showcase(creation: serial)
        save()
    }

    /// Ce que l'établi fait sentir sous le doigt.
    enum BenchFeel {
        /// Une perle (ou la monture) quitte le plateau du bas, passe au-dessus d'un emplacement libre, s'y pose, en est retirée.
        case pick, magnet, drop(slot: Int), remove
        case fuse
        case reveal(stars: Int)
    }

    func feel(_ feel: BenchFeel) {
        switch feel {
        case .pick: haptics.tick()
        case .magnet: haptics.tick()
        case .drop(let slot):
            haptics.softPop()
            audio.tick(step: slot)
        case .remove:
            haptics.tick()
            audio.tap()
        case .fuse:
            haptics.pop()
            audio.pop()
        case .reveal(let stars):
            haptics.reveal(tier: stars >= 4 ? 3 : 1)
            audio.reveal(.pearl, tier: min(3, max(0, stars - 2)))
        }
    }

    // MARK: - Écrins

    /// L'onglet Écrins existe dès le premier écrin (pas d'onglet verrouillé qui annonce quelque chose).
    var hasEcrins: Bool { player.ecrins > 0 || player.currentEcrin != nil || !player.jewelCards.isEmpty }
    /// Écrins à ouvrir, celui posé compris (pastille de l'onglet).
    var ecrinsToOpen: Int { player.ecrins + (player.currentEcrin == nil ? 0 : 1) }
    var ecrinPrice: Int { economy.ecrins.dustPrice }
    /// La rareté du bijou à l'écran (le scintillement, la lumière, le suspense en dépendent).
    var shownRarity: JewelRarity? { shownEcrin.map { catalog.jewelRarity($0.jewel.rarityId) } }
    /// La variante promise par l'écrin à l'écran, si l'éclat est parfait.
    var pendingVariant: JewelVariant? { shownEcrin?.variantIfPerfect.flatMap { catalog.jewelVariant($0) } }

    /// Pose l'écrin suivant s'il y en a un à ouvrir (bijou, angle d'éclat et variante tirés par le Core et sauvegardés).
    func prepareEcrin() {
        guard ecrinStage == .playing, glint == nil || shownEcrin != player.currentEcrin else { return }
        player.ensureEcrin(rng: rng)
        save()
        glintTicker?.cancel()
        ecrinThumb.reset()
        ecrinHingeDriving = false
        hinge.disarmIfOpen()
        hingeArmed = hinge.armed
        shownEcrin = player.currentEcrin
        glint = shownEcrin.map { GlintEngine(tuning: tuning, sweetAngle: $0.sweetAngle) }
        firstEcrin = shownEcrin != nil && player.jewelCards.isEmpty
        leather = Int(rng() * Double(EcrinArt.leathers.count)) % EcrinArt.leathers.count
        ecrinAngle = 0
        ecrinPhase = .closed
        glintCloseness = 0
        glintHold = 0
        glintPerfect = false
        variantRevealed = false
        perfectAt = nil
        ecrinRevealStartedAt = nil
        ecrinIsNew = false
        ecrinLastTick = 0
    }

    func ecrinDrag(translation: Double) {
        guard ecrinStage == .playing, glint != nil, !ecrinHingeDriving else { return }
        if ecrinPhase == .closed { haptics.prepare() }
        ecrinThumb.drag(translation: translation, tuning: tuning)
    }

    /// Lâché après l'angle d'éclat (zone de jeu passée), le couvercle finit seul, comme dans la webapp.
    func ecrinEndDrag() {
        guard ecrinStage == .playing, glint != nil, !ecrinHingeDriving else { return }
        let autoOpen = max(tuning.autoOpenFromAngle, tuning.glintMaxAngle + tuning.glintTolerance)
        ecrinThumb.end(tuning: tuning, autoOpenFrom: ecrinPhase == .opening ? autoOpen : nil)
    }

    /// VoiceOver : ouverture lente qui s'arrête sur l'angle d'éclat le temps d'un éclat parfait (comme l'huître
    /// ouverte par VoiceOver obtient un lustre régulier), puis jusqu'au bout.
    func openEcrinForAccessibility() {
        guard ecrinStage == .playing, let glint, glint.phase == .closed else { return }
        let sweet = glint.sweetAngle
        let holdMs = tuning.glintHoldMs
        Task { [weak self] in
            for (from, to, ms) in [(0.0, sweet, 1600.0), (sweet, sweet, holdMs + 300), (sweet, 180, 900)] {
                let start = ThumbSource.now
                while true {
                    guard let self, self.ecrinStage == .playing else { return }
                    let k = min(1, (ThumbSource.now - start) / ms)
                    let angle = from + (to - from) * k
                    if from == to { self.tickGlint() } else { self.handleEcrin(OpeningSample(angle: angle, time: ThumbSource.now), distance: 0) }
                    if k >= 1 { break }
                    try? await Task.sleep(for: .milliseconds(16))
                }
            }
        }
    }

    /// Toucher la carte (sur le Duo : refermer le téléphone) : écrin suivant, s'il y en a.
    func nextEcrin() {
        guard case .card = ecrinStage else { return }
        ecrinStage = .playing
        glint = nil
        prepareEcrin()
    }

    /// Un écrin acheté au comptoir (ou sur l'onglet Écrins vide) avec la poussière d'or.
    func buyEcrin() {
        guard player.buyEcrin() else { return }
        haptics.reveal(tier: 2)
        audio.purchase()
        save()
        if tab == .ecrins { prepareEcrin() }
    }

    private func ecrinHingeChanged(_ action: HingeAction) {
        switch action {
        case .none:
            break
        case .closed:
            if case .card = ecrinStage {
                nextEcrin()
            } else if ecrinStage == .playing, ecrinPhase == .resisting {
                handleEcrinRelease()
            }
            if ecrinPhase != .opening { ecrinHingeDriving = false }
        case .sample(let angle):
            guard ecrinStage == .playing, glint != nil, ecrinThumb.distance == 0 || ecrinHingeDriving else { return }
            if ecrinPhase == .closed { haptics.prepare() }
            ecrinHingeDriving = true
            handleEcrin(OpeningSample(angle: angle, time: ThumbSource.now), distance: angle / tuning.popAngle * tuning.resistanceDistance)
        }
    }

    private func handleEcrin(_ sample: OpeningSample, distance: Double) {
        guard let glint, ecrinStage == .playing else { return }
        let events = glint.push(sample)
        // Sur la charnière, pas de crans : le téléphone a déjà sa propre résistance (retour d'un testeur du Duo).
        if !ecrinHingeDriving, glint.phase == .resisting, distance - ecrinLastTick >= tuning.resistanceTickDistance {
            ecrinLastTick = distance
            haptics.tick()
            audio.tick(step: Int(distance / tuning.resistanceTickDistance))
        }
        handleGlint(events)
    }

    /// Le geste immobile n'envoie plus de mesures : le temps avance quand même (éclat parfait).
    private func tickGlint() {
        guard let glint, ecrinStage == .playing else { return }
        handleGlint(glint.tick(ThumbSource.now))
    }

    private func handleGlint(_ events: [GlintEvent]) {
        guard let glint else { return }
        ecrinAngle = glint.angle
        ecrinPhase = glint.phase
        glintCloseness = glint.closeness
        glintHold = glint.holdProgress
        for event in events {
            switch event {
            case .pop:
                popFeedback(hinge: ecrinHingeDriving)
                if !ecrinHingeDriving { ecrinThumb.lockAfterPop(tuning: tuning) }
                startGlintTicker()
            case .perfect:
                glintPerfect = true
                perfectAt = Date()
                haptics.reveal(tier: 2)
                audio.reward()
                if pendingVariant != nil {
                    variantRevealed = true
                    haptics.reveal(tier: 3)
                }
            case .reveal(let perfect):
                startEcrinReveal(perfect: perfect)
            }
        }
    }

    private func startGlintTicker() {
        glintTicker?.cancel()
        glintTicker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(16))
                guard let self, self.ecrinStage == .playing, self.ecrinPhase == .opening else { return }
                self.tickGlint()
            }
        }
    }

    private func handleEcrinRelease() {
        guard let glint else { return }
        glint.release()
        ecrinAngle = glint.angle
        ecrinPhase = glint.phase
        if glint.phase == .closed {
            ecrinThumb.reset()
            ecrinLastTick = 0
        }
    }

    /// Le bijou est révélé : sa carte est créée tout de suite (sauvegardée), puis montrée après le suspense.
    private func startEcrinReveal(perfect: Bool) {
        glintTicker?.cancel()
        guard let pending = shownEcrin else { return }
        ecrinIsNew = player.count(ofJewel: pending.jewel.rarityId) == 0
        guard let card = player.recordEcrin(perfect: perfect, now: Clock.nowMs) else { return }
        save()
        ecrinStage = .suspense
        let rarity = catalog.jewelRarity(pending.jewel.rarityId)
        // Même mise en scène que les trouvailles : — et ◆ discrets, ★ avec éclair ; la variante rare au maximum.
        let tier = card.variant != nil ? 3 : max(0, min(3, rarity.tier - 1))
        ecrinRevealStartedAt = Date()
        ecrinSuspenseMs = tuning.revealSuspenseMs(tier: tier)
        let suspense = ecrinSuspenseMs
        audio.lid()
        audio.setSuspense(true)
        Task { [weak self] in
            var elapsed = 0.0
            let pulse = self?.catalog.audio.pulseEveryMs ?? suspense
            while elapsed + pulse < suspense {
                try? await Task.sleep(for: .milliseconds(Int(pulse)))
                elapsed += pulse
                self?.haptics.suspensePulse(tier: tier)
                self?.audio.suspensePulse(tier: tier)
            }
            try? await Task.sleep(for: .milliseconds(Int(max(0, suspense - elapsed))))
            guard let self else { return }
            self.haptics.reveal(tier: tier)
            self.audio.setSuspense(false)
            self.audio.reveal(rarity.id == "toc" ? .empty : .pearl, tier: tier)
            self.showReputation()
            self.ecrinStage = .card(card)
        }
    }

    /// Partie d'avant les écrins : la fenêtre « des écrins t'attendent », au moment calme (après la fête et les succès).
    var ecrinCatchUpToShow: Int? {
        isCalm && player.levelUp == nil && player.achievementCatchUp == nil ? player.ecrinCatchUp : nil
    }

    func acknowledgeEcrinCatchUp() {
        guard player.ecrinCatchUp != nil else { return }
        player.acknowledgeEcrinCatchUp()
        save()
        audio.tap()
    }

    func sellJewel(_ card: JewelCard) {
        if let gained = player.sellJewel(serial: card.serial) { gainedDust(gained); showReputation() }
    }

    // MARK: - Moteur

    private func handle(_ sample: OpeningSample, distance: Double) {
        let events = engine.push(sample)
        angle = engine.angle
        phase = engine.phase
        inFragileZone = engine.inFragileZone && engine.phase == .opening
        // Même seuil d'alerte que la webapp (features/oyster/oysterScreen.ts).
        tooFast = inFragileZone && engine.velocity > tuning.maxSafeVelocity * 0.6

        // Sur la charnière, pas de crans : le téléphone a déjà sa propre résistance (retour d'un testeur du Duo).
        if !hingeDriving, engine.phase == .resisting, distance - lastTickDistance >= tuning.resistanceTickDistance {
            lastTickDistance = distance
            haptics.tick()
            audio.tick(step: Int(distance / tuning.resistanceTickDistance))
        }
        for event in events {
            switch event {
            case .pop:
                popFeedback(hinge: hingeDriving)
                if !hingeDriving { thumb.lockAfterPop(tuning: tuning) }
            case .crack:
                cracked = true
                if hingeDriving { haptics.softCrack() } else { haptics.crack() }
                // Comme la webapp : une huître vide n'a rien à fêler.
                if pearl.glow != nil { if hingeDriving { audio.hingeCrack() } else { audio.crack() } }
            case .reveal(let lustre, let wasCracked):
                startReveal(lustre: lustre, cracked: wasCracked)
            }
        }
    }

    /// La coquille (ou l'écrin) cède. Sur la charnière du Duo, un « bloup » doux : un claquement sec donnait
    /// l'impression de casser le téléphone (retour d'un testeur).
    private func popFeedback(hinge: Bool) {
        if hinge {
            haptics.softPop()
            audio.hingePop()
        } else {
            haptics.pop()
            audio.pop()
        }
    }

    private func handleRelease() {
        engine.release()
        angle = engine.angle
        phase = engine.phase
        inFragileZone = false
        tooFast = false
        if engine.phase == .closed {
            thumb.reset()
            lastTickDistance = 0
        }
    }

    private func startReveal(lustre: Lustre, cracked: Bool) {
        // iPhone Duo, huître ouverte au pouce : au premier lancement ce geste vaut choix ; ensuite, la relance de
        // l'après-tutoriel n'aura été montrée que le temps d'une huître.
        if hingeDevice, !hingeDriving {
            if !duoChoiceMade { chooseDuoPlay(hinge: false) } else if !hingePlay, !inTutorial, !duoTipDone { endDuoTip() }
        }
        stage = .suspense
        let tier = revealTier
        revealStartedAt = Date()
        revealAngle = engine.angle
        suspenseMs = tuning.revealSuspenseMs(tier: tier)
        player.refresh(now: Clock.nowMs, day: Clock.dayKey(), tuning: tuning)
        if let findId = current.findId {
            revealIsNew = !player.findCards.contains { $0.findId == findId }
        } else {
            revealIsNew = current.pearlId != "empty" && player.count(of: current.pearlId) == 0
        }
        let ecrinsBefore = player.ecrins
        let reveal = player.reveal(lustre: lustre, cracked: cracked, now: Clock.nowMs, rng: rng, thiefRng: thiefRng, tuning: tuning)
        revealEarnedEcrin = player.ecrins > ecrinsBefore
        if case .find(_, let dust) = reveal, dust > 0 { dustBump += 1 }
        save()
        Analytics.send(.oyster, ["kind": find?.id ?? pearl.id, "rarity": find.map { catalog.raritySymbols[$0.tier] } ?? pearl.rarity,
                                 "lustre": lustre.rawValue, "cracked": String(cracked), "input": hingeDriving ? "hinge" : "thumb",
                                 "tutorial": String(inTutorial)])
        if !inTutorial && player.oystersAvailable(now: Clock.nowMs, tuning: tuning) == 0 { Analytics.send(.tideOut) }
        let suspense = tuning.revealSuspenseMs(tier: tier)
        let style: Audio.RevealStyle = find != nil ? .find : pearl.id == "cursed" ? .cursed : pearl.glow == nil ? .empty : .pearl
        audio.lid()
        audio.setSuspense(true)
        Task { [weak self] in
            var elapsed = 0.0
            let pulse = self?.catalog.audio.pulseEveryMs ?? suspense
            while elapsed + pulse < suspense {
                try? await Task.sleep(for: .milliseconds(Int(pulse)))
                elapsed += pulse
                self?.haptics.suspensePulse(tier: tier)
                self?.audio.suspensePulse(tier: tier)
            }
            try? await Task.sleep(for: .milliseconds(Int(max(0, suspense - elapsed))))
            guard let self else { return }
            self.haptics.reveal(tier: tier)
            self.audio.setSuspense(false)
            self.audio.reveal(style, tier: tier)
            if tier >= 3 { self.flashAt = Date() }
            self.showReputation()
            if case .pearl(let card) = reveal, self.player.stolenCard?.serial == card.serial {
                self.beginTheft(reveal)
            } else {
                self.stage = .card(reveal)
            }
        }
    }

    /// Le poisson fond sur la perle, la happe, puis s'enfuit avec ; s'il n'est pas touché à temps, elle est perdue.
    private func beginTheft(_ reveal: Reveal) {
        theftStartedAt = Date()
        stage = .theft(reveal)
        audio.lid()
        let fish = fishThief
        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(Int(fish.arriveMs)))
            guard let self, case .theft = self.stage else { return }
            self.haptics.pop()
            self.audio.fish()
            UIAccessibility.post(notification: .announcement,
                                 argument: self.lagoon.octopus ? String(localized: "Une pieuvre emporte ta perle ! Action : l’attraper.")
                                                          : String(localized: "Un poisson emporte ta perle ! Action : l’attraper."))
            try? await Task.sleep(for: .milliseconds(Int(fish.fleeMs)))
            guard case .theft = self.stage else { return }
            _ = self.player.resolveTheft(caught: false)
            self.save()
            Analytics.send(.fish, ["caught": "false", "rarity": self.pearl.rarity])
            self.haptics.crack()
            self.audio.reveal(.empty, tier: 0)
            self.theftStartedAt = nil
            self.stage = .stolen(reveal)
        }
    }
}

extension GameModel.Stage {
    /// La carte (ou le message du poisson qui a filé) est à l'écran : toucher passe à l'huître suivante.
    var showsResult: Bool {
        switch self {
        case .card, .stolen: true
        default: false
        }
    }
}
