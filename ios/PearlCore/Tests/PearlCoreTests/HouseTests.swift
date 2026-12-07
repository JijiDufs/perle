// La Maison de Rose : lettres débloquées par niveau, lues une seule fois, étape de la maison selon le rang.
import Foundation
import Testing
@testable import PearlCore

private let catalog = Catalog.shared
private let tuning = catalog.tuning

private struct HouseCase: Decodable {
    let level: Int
    let chapters: [String]
    let stage: Int
}

private struct HouseParity: Decodable { let house: [HouseCase] }

/// Une partie finie du tutoriel, au niveau voulu (réputation tout juste suffisante, niveaux déjà fêtés).
private func player(level: Int) -> PlayerState {
    var player = PlayerState.new(seededRng(3), tuning, now: 0)
    player.oystersOpened = catalog.tutorialPearls.count
    player.reputation = (1..<level).reduce(0) { $0 + catalog.xpToNext($1) }
    player.rewardedLevel = level
    return player
}

@Test func lettresEtEtapesCommeLaWebapp() throws {
    let url = try #require(Bundle.module.url(forResource: "parity", withExtension: "json"))
    let cases = try JSONDecoder().decode(HouseParity.self, from: Data(contentsOf: url)).house
    #expect(!cases.isEmpty)
    for expected in cases {
        // La lettre de la barque (les lagons) est propre à l'app.
        #expect(catalog.chapters(upTo: expected.level).filter { $0.restores != .boat }.map(\.id) == expected.chapters, "niveau \(expected.level)")
        #expect(catalog.houseStage(level: expected.level) == expected.stage, "niveau \(expected.level)")
    }
}

@Test func pasDeLettrePendantLeTutoriel() {
    var player = player(level: 3)
    player.oystersOpened = 0
    #expect(player.availableChapters().isEmpty)
    #expect(player.readChapter("cle") == nil)
}

@Test func uneLettreLueRapporteUneFois() {
    var player = player(level: 3)
    #expect(player.unreadChapters().map(\.id) == ["cle", "lanterne"])
    let dust = player.dust, reputation = player.reputation
    #expect(player.readChapter("cle") == catalog.economy.house.letterRewardDust)
    #expect(player.dust == dust + catalog.economy.house.letterRewardDust)
    #expect(player.reputation == reputation + tuning.chapterRewardReputation)
    #expect(player.restoredFeatures() == [.door])
    #expect(player.readChapter("cle") == nil, "une seule fois")
    #expect(player.readChapter("enseigne") == nil, "pas encore arrivée (niveau 4)")
    #expect(player.unreadChapters().map(\.id) == ["lanterne"])
}

@Test func lesLettresDeLAppSontAussiEnAnglais() {
    // La lettre de l'établi mène à l'atelier (il existe depuis son lot) : elle ne l'annonce pas « pour bientôt ».
    for language in ["fr", "en"] {
        let etabli = catalog.localized(language).chapters.first { $0.id == "etabli" }
        #expect(etabli?.paragraphs.joined().lowercased().contains(language == "fr" ? "bientôt" : "soon") == false, "\(language)")
    }
    #expect(catalog.localized("en").chapters.first?.title == "The key under the shell")
    #expect(catalog.localized("en").chapters.map(\.level) == catalog.chapters.map(\.level))
}

@Test func unePartie12SeChargeSansRienPerdreAvecSesLettres() throws {
    // Une partie de la 1.2 (avant la Maison) : niveau 6, des écrins, de la poussière.
    var old = player(level: 6)
    old.dust = 123
    old.ecrins = 2
    var raw = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
    raw["chaptersRead"] = nil
    let loaded = try JSONDecoder().decode(PlayerState.self, from: JSONSerialization.data(withJSONObject: raw))
    var expected = old
    expected.chaptersRead = []
    #expect(loaded == expected, "rien de perdu")
    // Les lettres de ses niveaux l'attendent toutes, sans fête ni fenêtre de rattrapage.
    #expect(loaded.unreadChapters().map(\.id) == ["cle", "lanterne", "enseigne", "carnet", "etabli"])
    #expect(loaded.levelUp == nil && loaded.achievementCatchUp == nil)
}
