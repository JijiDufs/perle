// État du joueur de l'app iOS : huître en cours, cartes, numéros de série, stock d'huîtres,
// poussière d'or, skins et missions du jour. Toutes les règles sont ici, pas dans les écrans.

/// Une carte de perle, créée à chaque huître ouverte.
public struct PearlCard: Codable, Sendable, Equatable, Identifiable {
    public let serial: Int
    public let pearlId: String
    public let sizeMm: Double
    public let value: Double
    public let lustre: Lustre
    public let cracked: Bool
    /// Date de révélation (ms).
    public let foundAt: Double
    public let traits: PearlTraits?
    /// Achetée avec la poussière d'or plutôt que pêchée.
    public var fromDust: Bool?
    /// Mise en favori par le joueur : jamais revendue, ni à la main ni en lot.
    public var favorite: Bool?
    public var id: Int { serial }
}

/// Une carte de trouvaille (easter egg).
public struct FindCard: Codable, Sendable, Equatable, Identifiable {
    public let serial: Int
    public let findId: String
    public let value: Double
    public let foundAt: Double
    public var id: Int { serial }
}

/// Ce que révèle une huître.
public enum Reveal: Sendable, Equatable {
    case pearl(PearlCard)
    case find(FindCard, dust: Int)
    case empty(serial: Int)
}

/// Valeur d'une perle : taille, traits, fêlure (÷ 2).
public func pearlValue(_ pearlId: String, sizeMm: Double, cracked: Bool, traits: PearlTraits?, catalog: Catalog = .shared) -> Double {
    let pearl = catalog.pearl(pearlId)
    if pearl.baseValue == 0 { return 0 }
    let sizeFactor = sizeMm / ((pearl.sizeMm[0] + pearl.sizeMm[1]) / 2)
    return jsRound(pearl.baseValue * sizeFactor * (traits.map { traitsValueFactor($0, catalog: catalog) } ?? 1) * (cracked ? 0.5 : 1))
}

public func traitsValueFactor(_ traits: PearlTraits, catalog: Catalog = .shared) -> Double {
    let shape = catalog.shapes[traits.shape]?.value ?? 1
    let overtone = catalog.overtones[traits.overtone]?.value ?? 1
    let mark = traits.mark.flatMap { catalog.marks[$0]?.value } ?? 1
    return shape * overtone * mark
}

public struct PlayerState: Codable, Sendable, Equatable {
    /// L'huître posée devant le joueur, dans le lagon en cours, tirée à l'avance et sauvegardée (invariant 5).
    public var oyster: Oyster
    /// Le lagon où l'on pêche (Lagoons.swift) ; la Crique pour une partie d'avant les lagons.
    public var lagoon: String
    /// L'huître qui attend dans chacun des autres lagons déjà visités : tirée une fois, gardée jusqu'à ce qu'on l'ouvre.
    public var parkedOysters: [String: Oyster]
    public var drawState: DrawState
    /// Huîtres ouvertes d'affilée sans perle dorée ou mieux (la garantie affichée). Pas `drawState`, qui compte
    /// aussi l'huître posée : l'afficher trahirait une perle dorée déjà tirée.
    public var openedSinceGolden: Int
    public var nextSerial: Int
    public var pearlCards: [PearlCard]
    public var findCards: [FindCard]
    public var oystersOpened: Int
    public var dust: Int
    public var stock: StockState
    public var ownedSkins: [String]
    public var equippedSkin: String
    public var missions: DailyMissions?
    /// Huîtres ouvertes d'affilée sans fêlure.
    public var noCrackStreak: Int
    /// Pubs récompensées regardées aujourd'hui.
    public var adRewards: DailyCount?
    /// Calendrier de connexion et série de jours.
    public var login: LoginState
    /// La perle qu'un poisson vient de chiper : elle n'est pas dans la collection tant que le joueur
    /// ne l'a pas rattrapé (`resolveTheft`).
    public var stolenCard: PearlCard?
    /// Réputation totale ; le niveau s'en déduit (`Catalog.levelProgress`).
    public var reputation: Int
    /// Dernier niveau dont la récompense a été donnée (une seule fois par niveau).
    public var rewardedLevel: Int
    /// Montée de niveau pas encore fêtée à l'écran (attend un moment calme, jamais pendant le tutoriel).
    public var levelUp: LevelUp?
    /// Statistiques que comptent les succès.
    public var stats: PlayerStats
    /// Succès obtenus (identifiants, dans l'ordre d'obtention).
    public var achievements: [String]
    /// Succès obtenus dont la bannière n'a pas encore été montrée (au moment calme suivant).
    public var unseenAchievements: [String]
    /// Partie d'avant les succès : ceux remplis au chargement, à montrer en une fois.
    public var achievementCatchUp: AchievementCatchUp?
    /// Titre porté : l'identifiant du succès qui le donne (nil : aucun).
    public var title: String?
    /// Écrins à ouvrir (montées de niveau, poussière d'or), sans compter celui posé.
    public var ecrins: Int
    /// L'écrin posé, tiré à l'avance et sauvegardé (invariant 5).
    public var currentEcrin: PendingEcrin?
    public var jewelDraw: JewelDrawState
    public var jewelCards: [JewelCard]
    /// Partie d'avant les écrins (1.1 à 1.3) : écrins des niveaux déjà franchis, annoncés en une fenêtre.
    public var ecrinCatchUp: Int?
    /// Lettres de Rose lues (identifiants, dans l'ordre de lecture) : chacune restaure un élément de la Maison.
    public var chaptersRead: [String]
    /// Créations de l'atelier (Atelier.swift).
    public var craftedCards: [CraftedCard]
    /// La création posée dans la vitrine de la Maison (numéro de série) ; nil : la plus belle perle.
    public var showcaseCreation: Int?

    /// Nouvelle partie : stock plein, skin de départ, première huître (celle du tutoriel) déjà posée.
    public static func new(_ rng: Rng, _ tuning: Tuning, now: Double, catalog: Catalog = .shared) -> PlayerState {
        let first = nextOyster(oystersOpened: 0, .initial, rng, tuning, catalog: catalog)
        let starters = catalog.economy.skins.filter { $0.grant == "start" }.map(\.id)
        return PlayerState(
            oyster: first.oyster, lagoon: catalog.homeLagoon.id, parkedOysters: [:], drawState: first.drawState, openedSinceGolden: 0, nextSerial: 1, pearlCards: [], findCards: [], oystersOpened: 0,
            dust: 0, stock: StockState(count: tuning.oysterStockMax, lastRefillAt: now),
            ownedSkins: starters, equippedSkin: starters.first ?? "", missions: nil, noCrackStreak: 0, adRewards: nil,
            login: .initial, stolenCard: nil, reputation: 0, rewardedLevel: 1, levelUp: nil,
            stats: PlayerStats(), achievements: [], unseenAchievements: [], achievementCatchUp: nil, title: nil,
            ecrins: 0, currentEcrin: nil, jewelDraw: .initial, jewelCards: [], ecrinCatchUp: nil, chaptersRead: [],
            craftedCards: [], showcaseCreation: nil
        )
    }

    // MARK: - Temps qui passe

    /// Recharge le stock et renouvelle les missions si le jour a changé (`day` : AAAA-MM-JJ, heure locale).
    public mutating func refresh(now: Double, day: String, tuning: Tuning, catalog: Catalog = .shared) {
        stock = refreshStock(stock, now: now, tuning)
        if missions?.day != day { missions = DailyMissions.forDay(day, economy: catalog.economy) }
    }

    public func oystersAvailable(now: Double, tuning: Tuning) -> Int {
        refreshStock(stock, now: now, tuning).count
    }

    // MARK: - Ouvrir

    /// Le joueur en est encore aux premières huîtres, écrites à l'avance.
    public func isInTutorial(catalog: Catalog = .shared) -> Bool {
        catalog.isInTutorial(oystersOpened: oystersOpened)
    }

    /// L'huître en cours est ouverte : consomme une huître du stock (sauf celles du tutoriel, offertes),
    /// crée sa carte, fait avancer les statistiques, les missions et les succès, et pose la suivante. Parfois, un poisson chipe la perle
    /// (`stolenCard`) : elle n'entre dans la collection que si le joueur le rattrape. Le vol a son propre
    /// générateur (`thiefRng`, nil = pas de poisson) : le tirage des huîtres reste celui de la webapp.
    public mutating func reveal(lustre: Lustre, cracked: Bool, now: Double, rng: Rng, thiefRng: Rng? = nil, tuning: Tuning,
                                catalog: Catalog = .shared) -> Reveal {
        returnStolenPearl()
        let tutorial = isInTutorial(catalog: catalog)
        if !tutorial, let consumed = consumeOyster(stock, now: now, tuning) { stock = consumed }
        let serial = nextSerial
        let opened = oyster
        let result: Reveal
        if let findId = opened.findId {
            let find = catalog.find(findId)
            gainReputation(catalog.reputationForFind(tier: find.tier, discovery: !findCards.contains { $0.findId == findId }), catalog: catalog)
            let card = FindCard(serial: serial, findId: findId, value: find.value, foundAt: now)
            findCards.append(card)
            let bonus = find.effect == "dust" ? catalog.economy.goldCoinDust : 0
            dust += bonus
            result = .find(card, dust: bonus)
        } else if opened.pearlId == "empty" {
            gainReputation(catalog.reputationForPearl("empty", lustre: lustre, cracked: cracked, discovery: false), catalog: catalog)
            result = .empty(serial: serial)
        } else {
            gainReputation(catalog.reputationForPearl(opened.pearlId, lustre: lustre, cracked: cracked,
                                                      discovery: count(of: opened.pearlId) == 0), catalog: catalog)
            let card = PearlCard(
                serial: serial, pearlId: opened.pearlId, sizeMm: opened.sizeMm,
                value: pearlValue(opened.pearlId, sizeMm: opened.sizeMm, cracked: cracked, traits: opened.traits, catalog: catalog),
                lustre: lustre, cracked: cracked, foundAt: now, traits: opened.traits
            )
            pearlCards.append(card)
            result = .pearl(card)
        }
        nextSerial += 1
        oystersOpened += 1
        if oystersOpened % catalog.economy.ecrins.oysterEvery == 0 { ecrins += 1 }
        // Comme la webapp (progression.ts) : une huître vide ou une trouvaille n'a rien à fêler.
        let isPearl = opened.findId == nil && opened.pearlId != "empty"
        noCrackStreak = cracked && isPearl ? 0 : noCrackStreak + 1
        stats.bestCrackFreeStreak = max(stats.bestCrackFreeStreak, noCrackStreak)
        if opened.findId == nil && opened.pearlId == "empty" { stats.emptyOysters += 1 }
        if isPearl && !cracked && lustre == .S { stats.lustreS += 1 }

        missions?.advance(.open)
        if isPearl {
            if lustre == .S || lustre == .A { missions?.advance(.lustreA) }
            if lustre == .S { missions?.advance(.lustreS) }
            if catalog.tier(of: opened.pearlId) >= catalog.economy.rareMissionTier { missions?.advance(.rare) }
        }
        if opened.findId != nil { missions?.advance(.find) }
        missions?.reachStreak(.noCrack, noCrackStreak)

        // Compté sur les huîtres ouvertes : celles qui attendent dans un autre lagon n'y entrent pas (Lagoons.swift).
        // Avec un seul lagon, c'est ce que comptait `drawState` à cet instant (l'huître ouverte, pas encore la suivante).
        openedSinceGolden = opened.findId == nil && catalog.pearl(opened.pearlId).goldenOrBetter ? 0 : openedSinceGolden + 1
        drawNextOyster(rng: rng, tuning: tuning, catalog: catalog)

        if !tutorial, let thiefRng, case .pearl(let card) = result, thiefRng() < catalog.economy.fishThief.chance {
            pearlCards.removeLast()
            stolenCard = card
        }
        unlockAchievements(catalog: catalog)
        return result
    }

    /// Huîtres à ouvrir avant le prochain écrin gagné (un toutes les `oysterEvery`).
    public func oystersUntilEcrin(catalog: Catalog = .shared) -> Int {
        let every = catalog.economy.ecrins.oysterEvery
        return every - oystersOpened % every
    }

    /// Le joueur a touché le poisson à temps : la perle revient (avec un peu de poussière d'or), et ça compte
    /// pour les missions et les succès. Renvoie la poussière d'or gagnée.
    public mutating func catchThief(catalog: Catalog = .shared) -> Int {
        guard stolenCard != nil else { return 0 }
        let gained = resolveTheft(caught: true, catalog: catalog)
        stats.fishCaught += 1
        missions?.advance(.fish)
        unlockAchievements(catalog: catalog)
        return gained
    }

    /// La perle rejoint la collection, avec un peu de poussière d'or, ou le poisson a filé avec (elle est perdue).
    /// Renvoie la poussière d'or gagnée.
    public mutating func resolveTheft(caught: Bool, catalog: Catalog = .shared) -> Int {
        guard let card = stolenCard else { return 0 }
        stolenCard = nil
        guard caught else { return 0 }
        pearlCards.append(card)
        let bonus = catalog.economy.fishThief.catchBonusDust
        dust += bonus
        return bonus
    }

    /// Au plus combien d'huîtres à ouvrir (celle posée comprise) avant une perle dorée ou mieux.
    public func guaranteeIn(tuning: Tuning) -> Int {
        max(1, tuning.pityThreshold + 1 - openedSinceGolden)
    }

    /// Un vol resté en suspens (app fermée pendant la fuite) : la perle revient, sans la poussière d'or du poisson rattrapé.
    public mutating func returnStolenPearl() {
        guard let card = stolenCard else { return }
        stolenCard = nil
        pearlCards.append(card)
    }

    // MARK: - Collection et comptoir

    /// Nombre de cartes possédées pour une sorte de perle (encyclopédie).
    public func count(of pearlId: String) -> Int {
        pearlCards.filter { $0.pearlId == pearlId }.count
    }

    /// Ce qu'une carte apporte à la collection de sa sorte : son lustre, sa forme, son reflet, sa marque.
    private func variantKeys(_ card: PearlCard) -> [String] {
        ["lustre:\(card.lustre.rawValue)"]
            + [card.traits.map { "shape:\($0.shape)" }, card.traits.map { "overtone:\($0.overtone)" }, card.traits?.mark.map { "mark:\($0)" }].compactMap { $0 }
    }

    /// Les cartes qu'on ne revend jamais : par sorte, la plus chère pour chaque lustre, forme, reflet et marque possédés
    /// (à valeur égale, la plus ancienne).
    func keptSerials() -> Set<Int> {
        var kept = Set<Int>()
        for pearlId in Set(pearlCards.map(\.pearlId)) {
            var covered = Set<String>()
            for card in pearlCards.filter({ $0.pearlId == pearlId }).sorted(by: { ($0.value, -$0.serial) > ($1.value, -$1.serial) }) {
                let keys = variantKeys(card)
                if !covered.isSuperset(of: keys) { kept.insert(card.serial); covered.formUnion(keys) }
            }
        }
        return kept
    }

    /// Les doublons qu'on peut revendre d'un coup : tout sauf les cartes gardées (`keptSerials`), les perles à marque
    /// rare et les favoris.
    public func sellableDuplicates() -> [PearlCard] {
        let kept = keptSerials()
        return pearlCards.filter { !kept.contains($0.serial) && $0.traits?.mark == nil && $0.favorite != true }
    }

    /// Vrai si on peut revendre cette perle à la main : ni favori, ni la plus chère d'une de ses variantes.
    public func canSell(serial: Int) -> Bool {
        guard let card = pearlCards.first(where: { $0.serial == serial }) else { return false }
        return card.favorite != true && !keptSerials().contains(serial)
    }

    /// Met une perle en favori, ou l'en retire.
    public mutating func toggleFavorite(serial: Int) {
        guard let index = pearlCards.firstIndex(where: { $0.serial == serial }) else { return }
        pearlCards[index].favorite = pearlCards[index].favorite == true ? nil : true
    }

    /// Revend une perle, si `canSell` le permet. Renvoie la poussière gagnée.
    public mutating func sell(serial: Int, catalog: Catalog = .shared) -> Int? {
        guard canSell(serial: serial), let card = pearlCards.first(where: { $0.serial == serial }) else { return nil }
        pearlCards.removeAll { $0.serial == serial }
        let gained = catalog.sellDust(card.pearlId)
        dust += gained
        stats.sold += 1
        missions?.advance(.sell)
        unlockAchievements(catalog: catalog)
        return gained
    }

    /// Revend tous les doublons, perles et bijoux (voir `sellableDuplicates`, `sellableJewelDuplicates`).
    /// Renvoie la poussière gagnée.
    public mutating func sellAllDuplicates(catalog: Catalog = .shared) -> Int {
        let sold = sellableDuplicates()
        let soldJewels = sellableJewelDuplicates()
        let gained = sold.reduce(0) { $0 + catalog.sellDust($1.pearlId) } + soldJewels.reduce(0) { $0 + catalog.sellDust(jewel: $1.jewel.rarityId) }
        let serials = Set(sold.map(\.serial) + soldJewels.map(\.serial))
        pearlCards.removeAll { serials.contains($0.serial) }
        jewelCards.removeAll { serials.contains($0.serial) }
        dust += gained
        stats.sold += serials.count
        missions?.advance(.sell, by: serials.count)
        unlockAchievements(catalog: catalog)
        return gained
    }

    /// Nombre de bijoux possédés d'une rareté (encyclopédie).
    public func count(ofJewel rarityId: String) -> Int {
        jewelCards.filter { $0.jewel.rarityId == rarityId }.count
    }

    /// Les bijoux qu'on peut revendre d'un coup : on garde le plus bel exemplaire de chaque rareté
    /// et tous les bijoux à éclat parfait (ou à variante rare).
    public func sellableJewelDuplicates() -> [JewelCard] {
        var kept = Set<Int>()
        for rarityId in Set(jewelCards.map(\.jewel.rarityId)) {
            let best = jewelCards.filter { $0.jewel.rarityId == rarityId }
                .max { ($0.value, -$0.serial) < ($1.value, -$1.serial) }
            if let best { kept.insert(best.serial) }
        }
        return jewelCards.filter { !kept.contains($0.serial) && !$0.perfect }
    }

    /// Revend un bijou. Jamais le dernier exemplaire d'une rareté. Renvoie la poussière gagnée.
    public mutating func sellJewel(serial: Int, catalog: Catalog = .shared) -> Int? {
        guard let card = jewelCards.first(where: { $0.serial == serial }), count(ofJewel: card.jewel.rarityId) > 1 else { return nil }
        jewelCards.removeAll { $0.serial == serial }
        let gained = catalog.sellDust(jewel: card.jewel.rarityId)
        dust += gained
        stats.sold += 1
        missions?.advance(.sell)
        unlockAchievements(catalog: catalog)
        return gained
    }

    // MARK: - Écrins

    /// Pose un écrin s'il en reste à ouvrir et qu'aucun n'est posé : bijou, angle d'éclat et variante tirés maintenant.
    public mutating func ensureEcrin(rng: Rng, catalog: Catalog = .shared) {
        guard currentEcrin == nil, ecrins > 0 else { return }
        let rolled = catalog.rollJewel(jewelDraw, rng)
        currentEcrin = PendingEcrin(jewel: rolled.jewel, sweetAngle: catalog.rollSweetAngle(rng), variantIfPerfect: catalog.rollRareVariant(rng))
        jewelDraw = rolled.state
        ecrins -= 1
    }

    /// L'écrin posé est ouvert : sa carte (×1,5 sur un éclat parfait, ×2 avec la variante), la réputation,
    /// les statistiques et les succès.
    public mutating func recordEcrin(perfect: Bool, now: Double, catalog: Catalog = .shared) -> JewelCard? {
        guard let pending = currentEcrin else { return nil }
        let variant = perfect ? pending.variantIfPerfect : nil
        let t = catalog.tuning
        let multiplier = variant != nil ? t.glintRareVariantMultiplier : perfect ? t.glintPerfectMultiplier : 1
        let card = JewelCard(serial: nextSerial, jewel: pending.jewel, value: roundJewelValue(pending.jewel.value * multiplier),
                             perfect: perfect, variant: variant, foundAt: now)
        let discovery = count(ofJewel: pending.jewel.rarityId) == 0
        currentEcrin = nil
        nextSerial += 1
        jewelCards.append(card)
        if perfect { stats.perfectGlints += 1 }
        if variant != nil { stats.variants += 1 }
        gainReputation(catalog.reputationForEcrin(perfect: perfect, discovery: discovery), catalog: catalog)
        unlockAchievements(catalog: catalog)
        return card
    }

    /// Un écrin acheté au comptoir avec la poussière d'or.
    public mutating func buyEcrin(catalog: Catalog = .shared) -> Bool {
        let price = catalog.economy.ecrins.dustPrice
        guard dust >= price else { return false }
        dust -= price
        ecrins += 1
        return true
    }

    /// La fenêtre « des écrins t'attendent » a été vue.
    public mutating func acknowledgeEcrinCatchUp() {
        ecrinCatchUp = nil
    }

    // MARK: - Dépenser la poussière d'or

    /// Une huître de plus, quand le stock est vide.
    public mutating func buyOyster(catalog: Catalog = .shared) -> Bool {
        let price = catalog.economy.oysterDustPrice
        guard dust >= price else { return false }
        dust -= price
        stock.count += 1
        return true
    }

    /// Un skin acheté avec la poussière d'or (s'il est à vendre en poussière).
    public mutating func buySkin(_ skinId: String, catalog: Catalog = .shared) -> Bool {
        guard !ownedSkins.contains(skinId), let price = catalog.economy.skin(skinId)?.dustPrice, dust >= price else { return false }
        dust -= price
        ownedSkins.append(skinId)
        return true
    }

    /// Un skin reçu autrement (achat Apple, lien des inscrits).
    public mutating func grantSkin(_ skinId: String) {
        if !ownedSkins.contains(skinId) { ownedSkins.append(skinId) }
    }

    public mutating func equip(_ skinId: String) -> Bool {
        guard ownedSkins.contains(skinId) else { return false }
        equippedSkin = skinId
        return true
    }

    /// Un achat consommable de la boutique Apple (huîtres, poussière d'or ou écrins). Les écrins achetés se tirent comme
    /// les autres (`ensureEcrin`) : ils comptent pour la garantie ★.
    public mutating func grant(_ product: AppConsumable) {
        stock.count += product.oysters
        dust += product.dust
        ecrins += product.ecrins
    }

    // MARK: - Pub récompensée

    /// Pubs récompensées qu'il reste à regarder aujourd'hui (`day` : AAAA-MM-JJ, heure locale).
    public func adRewardsLeft(day: String, catalog: Catalog = .shared) -> Int {
        let watched = adRewards?.day == day ? adRewards?.count ?? 0 : 0
        return max(0, catalog.economy.rewardedAdsPerDay - watched)
    }

    /// Une pub regardée jusqu'au bout : des huîtres en plus (au-delà du maximum si besoin).
    /// nil si la limite du jour est atteinte.
    public mutating func claimAdReward(day: String, catalog: Catalog = .shared) -> Int? {
        guard adRewardsLeft(day: day, catalog: catalog) > 0 else { return nil }
        let watched = adRewards?.day == day ? adRewards?.count ?? 0 : 0
        adRewards = DailyCount(day: day, count: watched + 1)
        stock.count += catalog.economy.rewardedAdOysters
        return catalog.economy.rewardedAdOysters
    }

    // MARK: - Calendrier de connexion

    /// La case du jour peut être récupérée : une fois par jour, après le tutoriel.
    public func canClaimDaily(day: String, catalog: Catalog = .shared) -> Bool {
        !isInTutorial(catalog: catalog) && login.lastClaimDay != day
    }

    /// La case que donnerait le calendrier aujourd'hui.
    public func dailyReward(catalog: Catalog = .shared) -> CalendarReward {
        let calendar = catalog.economy.calendar
        return calendar[login.calendarIndex % calendar.count]
    }

    /// Récupère la case du jour (huîtres au-delà du maximum si besoin, poussière d'or) et fait avancer la série.
    /// nil si elle a déjà été récupérée aujourd'hui, ou pendant le tutoriel.
    public mutating func claimDaily(day: String, catalog: Catalog = .shared) -> CalendarReward? {
        guard canClaimDaily(day: day, catalog: catalog) else { return nil }
        let reward = dailyReward(catalog: catalog)
        login.claim(day: day, calendarLength: catalog.economy.calendar.count, jokerDays: catalog.economy.calendarJokerDays)
        stock.count += reward.oysters
        dust += reward.dust
        gainReputation(catalog.economy.levels.calendarReputation, catalog: catalog)
        unlockAchievements(catalog: catalog)
        return reward
    }

    // MARK: - Missions

    public mutating func recordShare() {
        missions?.advance(.share)
    }

    /// Récupère la récompense d'une mission terminée ; le bonus arrive avec la dernière des trois.
    public mutating func claimMission(at index: Int, catalog: Catalog = .shared) -> Int? {
        guard var daily = missions, daily.missions.indices.contains(index),
              daily.missions[index].isDone, !daily.missions[index].claimed else { return nil }
        daily.missions[index].claimed = true
        var gained = catalog.economy.missionRewardDust
        if !daily.bonusClaimed && daily.missions.allSatisfy(\.claimed) {
            daily.bonusClaimed = true
            gained += catalog.economy.missionBonusDust
        }
        missions = daily
        dust += gained
        stats.missions += 1
        gainReputation(catalog.economy.levels.missionReputation, catalog: catalog)
        unlockAchievements(catalog: catalog)
        return gained
    }
}

extension PlayerState {
    private enum CodingKeys: String, CodingKey {
        case oyster, lagoon, parkedOysters, drawState, openedSinceGolden, nextSerial, pearlCards, findCards, oystersOpened
        case dust, stock, ownedSkins, equippedSkin, missions, noCrackStreak, adRewards, login, stolenCard
        case reputation, rewardedLevel, levelUp
        case stats, achievements, unseenAchievements, achievementCatchUp, title
        case ecrins, currentEcrin, jewelDraw, jewelCards, ecrinCatchUp
        case chaptersRead
        case craftedCards, showcaseCreation
    }

    /// Les anciennes sauvegardes (sans poussière, stock ni skins) se chargent avec des valeurs de départ.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        oyster = try container.decode(Oyster.self, forKey: .oyster)
        // Partie d'avant les lagons : on pêchait à la Crique.
        lagoon = try container.decodeIfPresent(String.self, forKey: .lagoon) ?? Catalog.shared.homeLagoon.id
        parkedOysters = try container.decodeIfPresent([String: Oyster].self, forKey: .parkedOysters) ?? [:]
        drawState = try container.decode(DrawState.self, forKey: .drawState)
        // Partie d'avant la 1.1 : d'après `drawState`, sans l'huître posée ; si elle est dorée, on ne peut pas savoir
        // (0 : la garantie affichée est la plus longue, jamais fausse).
        openedSinceGolden = try container.decodeIfPresent(Int.self, forKey: .openedSinceGolden)
            ?? (Catalog.shared.pearl(oyster.pearlId).goldenOrBetter && oyster.findId == nil ? 0 : max(0, drawState.sinceGoldenOrBetter - 1))
        nextSerial = try container.decode(Int.self, forKey: .nextSerial)
        pearlCards = try container.decode([PearlCard].self, forKey: .pearlCards)
        findCards = try container.decode([FindCard].self, forKey: .findCards)
        oystersOpened = try container.decode(Int.self, forKey: .oystersOpened)
        dust = try container.decodeIfPresent(Int.self, forKey: .dust) ?? 0
        let tuning = Catalog.shared.tuning
        stock = try container.decodeIfPresent(StockState.self, forKey: .stock) ?? StockState(count: tuning.oysterStockMax, lastRefillAt: 0)
        let starters = Catalog.shared.economy.skins.filter { $0.grant == "start" }.map(\.id)
        ownedSkins = try container.decodeIfPresent([String].self, forKey: .ownedSkins) ?? starters
        equippedSkin = try container.decodeIfPresent(String.self, forKey: .equippedSkin) ?? (starters.first ?? "")
        missions = try container.decodeIfPresent(DailyMissions.self, forKey: .missions)
        noCrackStreak = try container.decodeIfPresent(Int.self, forKey: .noCrackStreak) ?? 0
        adRewards = try container.decodeIfPresent(DailyCount.self, forKey: .adRewards)
        login = try container.decodeIfPresent(LoginState.self, forKey: .login) ?? .initial
        stolenCard = try container.decodeIfPresent(PearlCard.self, forKey: .stolenCard)
        levelUp = try container.decodeIfPresent(LevelUp.self, forKey: .levelUp)
        rewardedLevel = try container.decodeIfPresent(Int.self, forKey: .rewardedLevel) ?? 1
        let savedStats = try container.decodeIfPresent(PlayerStats.self, forKey: .stats)
        stats = savedStats ?? Self.retroactiveStats(pearlCards: pearlCards, noCrackStreak: noCrackStreak)
        achievements = try container.decodeIfPresent([String].self, forKey: .achievements) ?? []
        unseenAchievements = try container.decodeIfPresent([String].self, forKey: .unseenAchievements) ?? []
        achievementCatchUp = try container.decodeIfPresent(AchievementCatchUp.self, forKey: .achievementCatchUp)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        let savedEcrins = try container.decodeIfPresent(Int.self, forKey: .ecrins)
        ecrins = savedEcrins ?? 0
        currentEcrin = try container.decodeIfPresent(PendingEcrin.self, forKey: .currentEcrin)
        jewelDraw = try container.decodeIfPresent(JewelDrawState.self, forKey: .jewelDraw) ?? .initial
        jewelCards = try container.decodeIfPresent([JewelCard].self, forKey: .jewelCards) ?? []
        ecrinCatchUp = try container.decodeIfPresent(Int.self, forKey: .ecrinCatchUp)
        // Partie d'avant la Maison : aucune lettre lue ; celles de son niveau l'attendent (pastille, pas de fenêtre).
        chaptersRead = try container.decodeIfPresent([String].self, forKey: .chaptersRead) ?? []
        // Partie d'avant l'atelier : aucune création ; l'atelier et ses pages sont là dès que la lettre de l'établi est lue.
        craftedCards = try container.decodeIfPresent([CraftedCard].self, forKey: .craftedCards) ?? []
        showcaseCreation = try container.decodeIfPresent(Int.self, forKey: .showcaseCreation)
        if let reputation = try container.decodeIfPresent(Int.self, forKey: .reputation) {
            self.reputation = reputation
        } else {
            // Partie de la 1.0 (avant les niveaux) : réputation rétroactive, d'après la collection, fêtée en une fois.
            reputation = 0
            gainReputation(Self.retroactiveReputation(pearlCards: pearlCards, findCards: findCards, oystersOpened: oystersOpened,
                                                      catalog: .shared))
            levelUp?.retroactive = true
        }
        // Partie d'avant les écrins (1.0 à 1.3) : ceux des huîtres déjà ouvertes et, pour les 1.1 à 1.3, des rangs déjà
        // franchis (une partie 1.0 les a eus ci-dessus), une seule fois. Avec la fête de niveau si elle attend encore
        // (une seule fenêtre), sinon dans leur propre fenêtre.
        if savedEcrins == nil {
            var owed = oystersOpened / Catalog.shared.economy.ecrins.oysterEvery
            if container.contains(.reputation), rewardedLevel > 1 {
                owed += (2...rewardedLevel).reduce(0) { $0 + Catalog.shared.levelReward($1).ecrins }
            }
            ecrins += owed
            if owed > 0, var up = levelUp {
                up.ecrins = (up.ecrins ?? 0) + owed
                levelUp = up
            } else if owed > 0 {
                ecrinCatchUp = owed
            }
        }
        // Partie d'avant les succès (1.0 à 1.2) : ceux déjà remplis sont donnés maintenant, montrés en une fenêtre.
        if savedStats == nil { unlockAchievements(catchUp: true) }
    }
}

/// Un compteur qui repart de zéro chaque jour.
public struct DailyCount: Codable, Sendable, Equatable {
    public let day: String
    public let count: Int

    public init(day: String, count: Int) {
        self.day = day
        self.count = count
    }
}

/// « N° 000042 ».
public func serialLabel(_ serial: Int) -> String {
    let digits = String(serial)
    return "N° " + String(repeating: "0", count: max(0, 6 - digits.count)) + digits
}
