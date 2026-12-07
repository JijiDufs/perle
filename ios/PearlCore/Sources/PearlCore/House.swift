// La Maison de Rose (miroir de src/core/house.ts) : les lettres de grand-mère Rose se débloquent avec les niveaux ;
// chaque lettre lue restaure un élément de la Maison et rapporte une récompense, une seule fois. La Maison grandit
// avec le rang. Lettres et montants : catalog.json (`chapters`, `APP_HOUSE`), réécrites pour l'app sans l'atelier.
import Foundation

/// Élément de la Maison restauré par une lettre de Rose (src/core/house.ts).
public enum HouseFeature: String, Codable, CaseIterable, Sendable {
    case door, lantern, sign, notebook, workbench, vitrine, box
    /// La barque de Rose, rendue par la lettre qui ouvre les lagons.
    case boat
}

/// Une lettre de Rose.
public struct Chapter: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let number: Int
    public internal(set) var title: String
    /// Niveau à partir duquel la lettre arrive.
    public let level: Int
    public let restores: HouseFeature
    /// Ce que la lettre restaure, dit simplement.
    public internal(set) var restoresLabel: String
    public internal(set) var paragraphs: [String]
}

/// Ce que rapporte une lettre lue dans l'app (`APP_HOUSE`) ; la réputation est celle de la webapp (`chapterRewardReputation`).
public struct HouseEconomy: Codable, Sendable, Equatable {
    public let letterRewardDust: Int
}

extension Catalog {
    /// Étape de la Maison, celle du rang : 0 cabane (Pêcheur), 1 l'étage (Perlier), 2 la boutique repeinte (Artisan),
    /// 3 Pearl Inc. et son salon (Joaillier), 4 l'aile du musée (Maître joaillier), 5 la tour (haute joaillerie).
    public func houseStage(level: Int) -> Int {
        ranks.firstIndex(of: rank(forLevel: level)) ?? 0
    }

    /// Lettres arrivées à ce niveau.
    public func chapters(upTo level: Int) -> [Chapter] {
        chapters.filter { level >= $0.level }
    }
}

extension PlayerState {
    /// La Maison s'ouvre à la fin du tutoriel (cahier §15).
    public func isHouseUnlocked(catalog: Catalog = .shared) -> Bool {
        !isInTutorial(catalog: catalog)
    }

    /// Lettres arrivées : celles des niveaux atteints, une fois le tutoriel fini. Une partie d'avant la Maison a tout de
    /// suite celles de son niveau, sans fenêtre (seulement la pastille de l'onglet).
    public func availableChapters(catalog: Catalog = .shared) -> [Chapter] {
        isHouseUnlocked(catalog: catalog) ? catalog.chapters(upTo: catalog.levelProgress(reputation: reputation).level) : []
    }

    public func unreadChapters(catalog: Catalog = .shared) -> [Chapter] {
        availableChapters(catalog: catalog).filter { !chaptersRead.contains($0.id) }
    }

    /// Éléments restaurés : ceux des lettres lues.
    public func restoredFeatures(catalog: Catalog = .shared) -> Set<HouseFeature> {
        Set(catalog.chapters.filter { chaptersRead.contains($0.id) }.map(\.restores))
    }

    /// Lit une lettre arrivée : elle restaure son élément et rapporte sa récompense, une seule fois. Rend la poussière
    /// d'or gagnée, nil si la lettre n'est pas lisible ou déjà lue.
    @discardableResult
    public mutating func readChapter(_ id: String, catalog: Catalog = .shared) -> Int? {
        guard availableChapters(catalog: catalog).contains(where: { $0.id == id }), !chaptersRead.contains(id) else { return nil }
        chaptersRead.append(id)
        let dust = catalog.economy.house.letterRewardDust
        self.dust += dust
        gainReputation(catalog.tuning.chapterRewardReputation, catalog: catalog)
        unlockAchievements(catalog: catalog)
        return dust
    }
}
