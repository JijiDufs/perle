// L'Atelier de l'app (lot « Atelier ») : les recettes et les métaux de la webapp (src/core/atelier.ts), avec les
// montants et le mini-jeu de l'app (`APP_ATELIER`, src/core/appEconomy.ts). Le joueur choisit lui-même ses perles,
// les pose sur l'établi, puis fusionne : au bouton, ou en refermant son iPhone Duo.
// Écart avec la webapp (src/core/setting.ts) : pas de geste de sertissage noté. Les étoiles viennent seulement des
// perles choisies, pour que la note soit la même au bouton et à la charnière (même jeu sur les deux appareils).
import Foundation

/// Le métal d'une monture.
public struct Metal: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public internal(set) var name: String
    public let color: String
    /// Prix de la monture en poussière d'or (app : `APP_ATELIER.mountDust`).
    public let price: Int
    /// Valeur ajoutée à la création.
    public let value: Double
}

/// Une page du carnet de Rose.
public struct Recipe: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public internal(set) var name: String
    /// bague, boucles, bracelet, broche, collier, pendentif.
    public let type: String
    /// La sorte de perle demandée ; nil : n'importe laquelle.
    public let pearl: String?
    public let count: Int
    public let metal: String
    /// Niveau où la page est retrouvée.
    public let level: Int
    /// Multiplicateur de la valeur des perles.
    public let multiplier: Double
    public internal(set) var flavor: String
}

public struct AtelierCatalog: Codable, Sendable {
    public struct Reputation: Codable, Sendable, Equatable {
        public let craft: Int
        /// En plus, pour une création 5 étoiles.
        public let fiveStars: Int
    }
    public struct Stars: Codable, Sendable, Equatable {
        /// Note de chaque lustre (S, A, B, C), de 0 à 1.
        public let lustre: [String: Double]
        public let crackedFactor: Double
        public let qualityWeight: Double
        public let harmonyWeight: Double
    }
    public internal(set) var recipes: [Recipe]
    public internal(set) var metals: [Metal]
    /// La lettre de Rose qui ouvre l'atelier.
    public let opensWithChapter: String
    public let reputation: Reputation
    public let stars: Stars
    /// iPhone Duo : après « Prêt », refermer le téléphone fusionne pendant ce temps (s).
    public let readySeconds: Double
}

/// Ce qui compte d'une perle pour la note d'une création.
public struct CraftPearl: Codable, Sendable, Equatable {
    public let lustre: Lustre
    public let cracked: Bool
    public let shape: String?
    public let overtone: String?

    public init(lustre: Lustre, cracked: Bool, shape: String?, overtone: String?) {
        self.lustre = lustre
        self.cracked = cracked
        self.shape = shape
        self.overtone = overtone
    }
}

/// Une perle sertie dans une création : ce qu'il reste de sa carte (pour la montrer, et pour la note).
public struct SetPearl: Codable, Sendable, Equatable {
    public let pearlId: String
    public let sizeMm: Double
    public let value: Double
    public let lustre: Lustre
    public let cracked: Bool
    public let traits: PearlTraits?

    public init(_ card: PearlCard) {
        pearlId = card.pearlId
        sizeMm = card.sizeMm
        value = card.value
        lustre = card.lustre
        cracked = card.cracked
        traits = card.traits
    }

    var forStars: CraftPearl { CraftPearl(lustre: lustre, cracked: cracked, shape: traits?.shape, overtone: traits?.overtone) }
}

/// Une création de l'atelier : une carte à part, faite par le joueur.
public struct CraftedCard: Codable, Sendable, Equatable, Identifiable {
    public let serial: Int
    public let recipeId: String
    public let metal: String
    public let pearls: [SetPearl]
    /// 1 à 5.
    public let stars: Int
    public let value: Double
    public let foundAt: Double
    public var id: Int { serial }
}

/// Ce que donnerait la fusion des perles posées : montré au joueur avant qu'il ne fusionne.
public struct CraftPreview: Sendable, Equatable {
    public let quality: Double
    public let harmony: Double
    public let stars: Int
    public let value: Double
}

/// Une perle qu'on peut poser sur l'établi. `kept` : la règle de revente la garde (la plus belle d'un lustre, d'une
/// forme, d'un reflet ou d'une marque de sa sorte) ; le joueur peut la choisir, après un avertissement.
public struct CraftCandidate: Sendable, Equatable, Identifiable {
    public let card: PearlCard
    public let kept: Bool
    public var id: Int { card.serial }
}

/// Pourquoi on ne peut pas fusionner.
public enum CraftBlocker: Sendable, Equatable {
    /// L'atelier n'est pas ouvert, ou la page n'est pas encore retrouvée.
    case locked
    /// Il manque des perles, ou l'une d'elles ne convient pas (mauvaise sorte, favori, déjà partie).
    case pearls
    /// Il manque de la poussière d'or pour la monture.
    case dust(missing: Int)
}

extension Catalog {
    public func recipe(_ id: String) -> Recipe? {
        atelier.recipes.first { $0.id == id }
    }

    public func metal(_ id: String) -> Metal? {
        atelier.metals.first { $0.id == id }
    }

    /// Qualité des perles (0…1) : la moyenne de leur lustre, divisé par deux si la perle est fêlée.
    public func craftQuality(_ pearls: [CraftPearl]) -> Double {
        let stars = atelier.stars
        return pearls.reduce(0) { $0 + (stars.lustre[$1.lustre.rawValue] ?? 0) * ($1.cracked ? stars.crackedFactor : 1) } / Double(pearls.count)
    }

    /// Accord des perles (0…1) : le plus grand groupe de même reflet ou de même forme, 0 si toutes diffèrent.
    public func craftHarmony(_ pearls: [CraftPearl]) -> Double {
        guard pearls.count >= 2 else { return 1 }
        func largest(_ key: (CraftPearl) -> String?) -> Int {
            max(1, Dictionary(grouping: pearls.compactMap(key), by: { $0 }).values.map(\.count).max() ?? 1)
        }
        return Double(max(largest(\.shape), largest(\.overtone)) - 1) / Double(pearls.count - 1)
    }

    /// Étoiles d'une création, de 1 à 5 : seulement les perles choisies.
    public func craftStars(_ pearls: [CraftPearl]) -> Int {
        let stars = atelier.stars
        let score = pearls.count < 2 ? craftQuality(pearls) : stars.qualityWeight * craftQuality(pearls) + stars.harmonyWeight * craftHarmony(pearls)
        return max(1, min(5, Int(jsRound(1 + 4 * score))))
    }

    /// Valeur d'une création : comme la webapp (`craft` dans atelier.ts).
    public func craftValue(pearlsValue: Double, multiplier: Double, stars: Int, metalValue: Double) -> Double {
        jsRound(pearlsValue * multiplier * (0.8 + 0.1 * Double(stars)) + metalValue)
    }
}

extension PlayerState {
    /// L'atelier s'ouvre en lisant la lettre de l'établi : la pièce se rallume et on y entre.
    public func isAtelierOpen(catalog: Catalog = .shared) -> Bool {
        chaptersRead.contains(catalog.atelier.opensWithChapter)
    }

    /// Les pages du carnet déjà retrouvées (celles des niveaux atteints), une fois l'atelier ouvert.
    public func availableRecipes(catalog: Catalog = .shared) -> [Recipe] {
        guard isAtelierOpen(catalog: catalog) else { return [] }
        let level = catalog.levelProgress(reputation: reputation).level
        return catalog.atelier.recipes.filter { level >= $0.level }
    }

    /// Niveau où la prochaine page sera retrouvée ; nil quand le carnet est complet.
    public func nextRecipeLevel(catalog: Catalog = .shared) -> Int? {
        let level = catalog.levelProgress(reputation: reputation).level
        return catalog.atelier.recipes.map(\.level).filter { $0 > level }.min()
    }

    /// Les perles qu'on peut poser pour cette recette : la bonne sorte, jamais un favori. D'abord celles que la revente
    /// ne garde pas, les plus belles en tête ; rien n'est choisi à la place du joueur.
    public func craftCandidates(for recipe: Recipe, catalog: Catalog = .shared) -> [CraftCandidate] {
        let kept = keptSerials()
        let score = { (card: PearlCard) in catalog.craftQuality([SetPearl(card).forStars]) }
        return pearlCards
            .filter { (recipe.pearl == nil || $0.pearlId == recipe.pearl) && $0.favorite != true }
            .map { CraftCandidate(card: $0, kept: kept.contains($0.serial)) }
            .sorted { a, b in
                if a.kept != b.kept { return !a.kept }
                if score(a.card) != score(b.card) { return score(a.card) > score(b.card) }
                return (a.card.value, -a.card.serial) > (b.card.value, -b.card.serial)
            }
    }

    /// Les cartes posées, dans l'ordre, si elles conviennent toutes à la recette (bonne sorte, pas de favori, pas deux
    /// fois la même).
    private func craftCards(_ recipe: Recipe, serials: [Int]) -> [PearlCard]? {
        guard Set(serials).count == serials.count, serials.count <= recipe.count else { return nil }
        var cards: [PearlCard] = []
        for serial in serials {
            guard let card = pearlCards.first(where: { $0.serial == serial }), card.favorite != true,
                  recipe.pearl == nil || card.pearlId == recipe.pearl else { return nil }
            cards.append(card)
        }
        return cards
    }

    /// Note et valeur que donneraient les perles posées (au moins une), pour les montrer avant la fusion.
    public func craftPreview(_ recipe: Recipe, serials: [Int], catalog: Catalog = .shared) -> CraftPreview? {
        guard let cards = craftCards(recipe, serials: serials), !cards.isEmpty, let metal = catalog.metal(recipe.metal) else { return nil }
        let pearls = cards.map { SetPearl($0).forStars }
        let stars = catalog.craftStars(pearls)
        let value = catalog.craftValue(pearlsValue: cards.reduce(0) { $0 + $1.value }, multiplier: recipe.multiplier, stars: stars, metalValue: metal.value)
        return CraftPreview(quality: catalog.craftQuality(pearls), harmony: catalog.craftHarmony(pearls), stars: stars, value: value)
    }

    /// Ce qui empêche de fusionner ; nil : on peut.
    public func craftBlocker(_ recipe: Recipe, serials: [Int], catalog: Catalog = .shared) -> CraftBlocker? {
        guard availableRecipes(catalog: catalog).contains(where: { $0.id == recipe.id }), let metal = catalog.metal(recipe.metal) else { return .locked }
        guard let cards = craftCards(recipe, serials: serials), cards.count == recipe.count else { return .pearls }
        return dust >= metal.price ? nil : .dust(missing: metal.price - dust)
    }

    /// Fusionne : consomme les perles posées et la monture, crée la carte, donne la réputation, fait avancer les
    /// statistiques et les succès. nil si quelque chose l'empêche (rien n'est alors consommé).
    public mutating func craft(_ recipeId: String, serials: [Int], now: Double, catalog: Catalog = .shared) -> CraftedCard? {
        guard let recipe = catalog.recipe(recipeId), craftBlocker(recipe, serials: serials, catalog: catalog) == nil,
              let cards = craftCards(recipe, serials: serials), let metal = catalog.metal(recipe.metal),
              let preview = craftPreview(recipe, serials: serials, catalog: catalog) else { return nil }
        let card = CraftedCard(serial: nextSerial, recipeId: recipe.id, metal: metal.id, pearls: cards.map(SetPearl.init),
                               stars: preview.stars, value: preview.value, foundAt: now)
        let used = Set(serials)
        pearlCards.removeAll { used.contains($0.serial) }
        dust -= metal.price
        nextSerial += 1
        craftedCards.append(card)
        stats.crafted += 1
        if card.stars == 5 { stats.fiveStars += 1 }
        let reputation = catalog.atelier.reputation
        gainReputation(reputation.craft + (card.stars == 5 ? reputation.fiveStars : 0), catalog: catalog)
        unlockAchievements(catalog: catalog)
        return card
    }

    /// La création posée dans la vitrine de la Maison, si le joueur en a choisi une et qu'il l'a toujours.
    /// Les créations dans l'ordre choisi à la collection : « rareté » = les étoiles, puis la valeur.
    public func creations(sortedBy sort: CardSort) -> [CraftedCard] {
        craftedCards.sorted { a, b in
            switch sort {
            case .rarity: a.stars != b.stars ? a.stars > b.stars : a.value != b.value ? a.value > b.value : a.serial > b.serial
            case .recent: a.foundAt != b.foundAt ? a.foundAt > b.foundAt : a.serial > b.serial
            case .value: a.value != b.value ? a.value > b.value : a.serial > b.serial
            }
        }
    }

    public var showcasedCreation: CraftedCard? {
        showcaseCreation.flatMap { serial in craftedCards.first { $0.serial == serial } }
    }

    /// Pose une création dans la vitrine de la Maison, ou la retire (nil : la vitrine reprend la plus belle perle).
    public mutating func showcase(creation serial: Int?) {
        showcaseCreation = serial.flatMap { serial in craftedCards.contains { $0.serial == serial } ? serial : nil }
    }
}

/// La presse de l'atelier sur l'iPhone Duo : refermer le téléphone ne fusionne que si le joueur vient de dire « Prêt »
/// (tous les emplacements remplis, rappel de ce qui sera consommé). Refermer son téléphone pour le ranger ne détruit
/// donc jamais de perles ; passé `readySeconds`, il faut reconfirmer.
public struct AtelierPress: Sendable, Equatable {
    /// Jusqu'à quand la fermeture fusionne (ms) ; nil : pas prête.
    public private(set) var readyUntil: Double?

    public init() {}

    /// Le joueur a confirmé « Prêt ».
    public mutating func arm(now: Double, seconds: Double) {
        readyUntil = now + seconds * 1000
    }

    /// Une perle retirée, l'écran quitté, « Annuler » : la presse n'est plus prête.
    public mutating func disarm() {
        readyUntil = nil
    }

    public func isReady(now: Double) -> Bool {
        readyUntil.map { now <= $0 } ?? false
    }

    /// Le téléphone vient de se refermer : vrai s'il faut fusionner (une seule fois).
    public mutating func closed(now: Double) -> Bool {
        let ready = isReady(now: now)
        readyUntil = nil
        return ready
    }
}
