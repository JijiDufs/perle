// L'atelier : ouverture par la lettre de l'établi, pages du carnet, perles choisies par le joueur (jamais un favori,
// une perle gardée signalée), note en étoiles comme le TypeScript, fusion, presse du Duo, sauvegarde d'avant le lot.
import Foundation
import Testing
@testable import PearlCore

private let catalog = Catalog.shared
private let tuning = catalog.tuning

private struct CraftCase: Decodable {
    let pearls: [CraftPearl]
    let quality: Double
    let harmony: Double
    let stars: Int
    let pearlsValue: Double
    let recipeId: String
    let value: Double
}

private struct CraftParity: Decodable { let crafts: [CraftCase] }

/// Une partie au niveau voulu, tutoriel fini, la lettre de l'établi lue si elle est arrivée.
private func crafter(level: Int, dust: Int = 500) -> PlayerState {
    var player = PlayerState.new(seededRng(3), tuning, now: 0)
    player.oystersOpened = catalog.tutorialPearls.count
    player.reputation = (1..<level).reduce(0) { $0 + catalog.xpToNext($1) }
    player.rewardedLevel = level
    for chapter in player.availableChapters() { player.readChapter(chapter.id) }
    // Les lettres ont donné de la réputation et de la poussière : on revient au niveau et à la bourse voulus.
    player.reputation = (1..<level).reduce(0) { $0 + catalog.xpToNext($1) }
    player.levelUp = nil
    player.rewardedLevel = level
    player.dust = dust
    return player
}

private extension PlayerState {
    /// Ajoute une perle à la collection ; rend son numéro de série.
    @discardableResult
    mutating func add(_ pearlId: String, _ lustre: Lustre = .B, cracked: Bool = false, shape: String = "ronde", overtone: String = "argente",
                      value: Double = 100, favorite: Bool = false) -> Int {
        let serial = nextSerial
        pearlCards.append(PearlCard(serial: serial, pearlId: pearlId, sizeMm: 8, value: value, lustre: lustre, cracked: cracked, foundAt: 0,
                                    traits: PearlTraits(shape: shape, overtone: overtone, mark: nil, seed: 0.5), fromDust: nil,
                                    favorite: favorite ? true : nil))
        nextSerial += 1
        return serial
    }
}

@Test func etoilesEtValeurCommeLeTypeScript() throws {
    let url = try #require(Bundle.module.url(forResource: "parity", withExtension: "json"))
    let cases = try JSONDecoder().decode(CraftParity.self, from: Data(contentsOf: url)).crafts
    #expect(cases.count >= 10)
    for (i, expected) in cases.enumerated() {
        #expect(catalog.craftQuality(expected.pearls) == expected.quality, "cas \(i)")
        #expect(catalog.craftHarmony(expected.pearls) == expected.harmony, "cas \(i)")
        #expect(catalog.craftStars(expected.pearls) == expected.stars, "cas \(i)")
        let recipe = try #require(catalog.recipe(expected.recipeId))
        let metal = try #require(catalog.metal(recipe.metal))
        #expect(catalog.craftValue(pearlsValue: expected.pearlsValue, multiplier: recipe.multiplier, stars: expected.stars, metalValue: metal.value) == expected.value, "cas \(i)")
    }
}

@Test func lAtelierSOuvreAvecLaLettreDeLEtabli() {
    var player = crafter(level: 5)
    #expect(!player.isAtelierOpen() && player.availableRecipes().isEmpty, "pas avant la lettre (niveau 6)")
    player = crafter(level: 6)
    #expect(player.isAtelierOpen())
    // Les pages des niveaux 5 et 6 sont là d'emblée ; la suivante au niveau 7.
    #expect(player.availableRecipes().map(\.id) == ["premiere-lueur", "jumelles", "maree-basse"])
    #expect(player.nextRecipeLevel() == 7)
    #expect(crafter(level: 12).availableRecipes().count == catalog.atelier.recipes.count)
    #expect(crafter(level: 12).nextRecipeLevel() == nil)
    // Lettre arrivée mais pas lue : l'atelier reste fermé (la pièce dort encore).
    var unread = crafter(level: 6)
    unread.chaptersRead.removeAll { $0 == "etabli" }
    #expect(!unread.isAtelierOpen() && unread.availableRecipes().isEmpty)
}

@Test func lesMonturesSontCellesDeLApp() {
    #expect(catalog.atelier.metals.map(\.price) == [20, 50, 60, 120])
    #expect(catalog.atelier.recipes.count == 8)
    #expect(catalog.atelier.recipes.allSatisfy { catalog.metal($0.metal) != nil })
    #expect(catalog.atelier.recipes.allSatisfy { $0.pearl.map { id in catalog.pearls.contains { $0.id == id } } ?? true })
}

@Test func unFavoriNEstJamaisProposeNiConsomme() throws {
    var player = crafter(level: 6)
    let recipe = try #require(catalog.recipe("jumelles"))
    let favorite = player.add("rose", .S, favorite: true)
    let a = player.add("rose"), b = player.add("rose"), white = player.add("white")
    #expect(!player.craftCandidates(for: recipe).contains { $0.card.serial == favorite })
    #expect(!player.craftCandidates(for: recipe).contains { $0.card.serial == white }, "pas la bonne sorte")
    #expect(player.craftBlocker(recipe, serials: [favorite, a]) == .pearls)
    // Favori, mauvaise sorte, deux fois la même perle : refusé.
    for serials in [[favorite, a], [a, white], [a, a]] {
        let refused = player.craft("jumelles", serials: serials, now: 1)
        #expect(refused == nil, "\(serials)")
    }
    #expect(player.pearlCards.count == 4 && player.dust == 500, "rien n'est consommé quand la fusion est refusée")
    let made = player.craft("jumelles", serials: [a, b], now: 1)
    #expect(made != nil)
    #expect(player.pearlCards.map(\.serial) == [favorite, white])
}

@Test func unePerleGardeeEstSignaleeEtPasseApresLesAutres() throws {
    var player = crafter(level: 6)
    let recipe = try #require(catalog.recipe("jumelles"))
    // La plus chère de sa sorte (et de chacune de ses variantes) est gardée par la règle de revente.
    let best = player.add("rose", .S, value: 900)
    let plain = player.add("rose", .S, value: 100), other = player.add("rose", .B, value: 50)
    let candidates = player.craftCandidates(for: recipe)
    #expect(candidates.first { $0.card.serial == best }?.kept == true)
    #expect(candidates.first { $0.card.serial == plain }?.kept == false)
    // Le lustre B n'existe qu'une fois : gardée aussi.
    #expect(candidates.first { $0.card.serial == other }?.kept == true)
    #expect(candidates.map(\.card.serial) == [plain, best, other], "d'abord ce que la revente ne garde pas, puis les plus belles")
    for candidate in candidates { #expect(candidate.kept == !player.canSell(serial: candidate.card.serial)) }
    // Le joueur peut la choisir lui-même : la fusion l'accepte.
    let made = player.craft("jumelles", serials: [best, plain], now: 1)
    #expect(made?.pearls.map(\.value) == [900, 100])
}

@Test func fusionnerConsommeLesPerlesEtLaMonture() throws {
    var player = crafter(level: 8, dust: 60)
    let recipe = try #require(catalog.recipe("rivage"))
    let serials = (0..<7).map { _ in player.add("white", .S, shape: "ronde", overtone: "rose", value: 200) }
    #expect(player.craftBlocker(recipe, serials: Array(serials.prefix(6))) == .pearls)
    #expect(player.craftPreview(recipe, serials: Array(serials.prefix(3)))?.stars == 5, "aperçu dès la première perle posée")
    let preview = try #require(player.craftPreview(recipe, serials: serials))
    #expect(preview.stars == 5 && preview.quality == 1 && preview.harmony == 1)
    let before = player.reputation
    let serial = player.nextSerial
    let made = player.craft("rivage", serials: serials, now: 42)
    let card = try #require(made)
    #expect(card.serial == serial && card.recipeId == "rivage" && card.metal == "or" && card.stars == 5 && card.foundAt == 42)
    #expect(card.value == preview.value && card.pearls.count == 7)
    #expect(card.pearls.first?.traits?.overtone == "rose", "la carte garde les traits des perles serties")
    #expect(player.pearlCards.isEmpty && player.craftedCards == [card])
    #expect(player.stats.crafted == 1 && player.stats.fiveStars == 1)
    #expect(player.hasAchievement("fait-main") && player.hasAchievement("rivage") && player.hasAchievement("cinq-etoiles"))
    let rewards = ["fait-main", "rivage", "cinq-etoiles"].compactMap { catalog.achievement($0) }.map { catalog.reward(of: $0) }
    #expect(player.reputation - before == catalog.atelier.reputation.craft + catalog.atelier.reputation.fiveStars + rewards.reduce(0) { $0 + $1.reputation })
    // La monture d'or coûte 50 ✦ ; une création ne rapporte pas de poussière, seulement celle de ses succès.
    #expect(player.dust == 60 - 50 + rewards.reduce(0) { $0 + $1.dust })
}

@Test func pasDeFusionSansPoussiereNiPageRetrouvee() throws {
    var player = crafter(level: 6, dust: 19)
    let ring = try #require(catalog.recipe("premiere-lueur"))
    let pearl = player.add("black")
    #expect(player.craftBlocker(ring, serials: [pearl]) == .dust(missing: 1), "la monture d'argent coûte 20 ✦")
    let refused = player.craft("premiere-lueur", serials: [pearl], now: 1)
    #expect(refused == nil)
    player.dust = 20
    let rivage = try #require(catalog.recipe("rivage"))
    #expect(player.craftBlocker(rivage, serials: []) == .locked, "page du niveau 8")
    // N'importe quelle perle convient à « Première lueur ».
    let made = player.craft("premiere-lueur", serials: [pearl], now: 1)
    let card = try #require(made)
    #expect(card.pearls.map(\.pearlId) == ["black"])
    #expect(player.dust == (catalog.achievement("fait-main").map { catalog.reward(of: $0).dust } ?? 0), "20 ✦ de monture, puis le succès du premier bijou")
    // Lustre B, une seule perle : la qualité seule (1 + 4 × 0,6 = 3,4).
    #expect(card.stars == 3)
}

@Test func uneCreationPeutAllerEnVitrine() throws {
    var player = crafter(level: 6)
    let pearl = player.add("white")
    let made = player.craft("premiere-lueur", serials: [pearl], now: 1)
    let card = try #require(made)
    #expect(player.showcasedCreation == nil)
    player.showcase(creation: 9999)
    #expect(player.showcaseCreation == nil, "une création qu'on n'a pas")
    player.showcase(creation: card.serial)
    #expect(player.showcasedCreation == card)
    player.showcase(creation: nil)
    #expect(player.showcasedCreation == nil)
}

@Test func unePartieDAvantLAtelierSeChargeSansRienPerdre() throws {
    var old = crafter(level: 9)
    old.add("white", .S)
    old.stats.sold = 4
    // Une sauvegarde d'avant le lot : sans créations, sans vitrine choisie, sans les nouvelles statistiques.
    var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
    json.removeValue(forKey: "craftedCards")
    json.removeValue(forKey: "showcaseCreation")
    var stats = try #require(json["stats"] as? [String: Any])
    stats.removeValue(forKey: "crafted")
    stats.removeValue(forKey: "fiveStars")
    json["stats"] = stats
    let loaded = try JSONDecoder().decode(PlayerState.self, from: JSONSerialization.data(withJSONObject: json))
    #expect(loaded == old, "rien de perdu, rien d'ajouté")
    #expect(loaded.craftedCards.isEmpty && loaded.showcaseCreation == nil && loaded.stats.sold == 4)
    // L'atelier et les pages déjà gagnées sont là d'emblée, sans fête ni fenêtre.
    #expect(loaded.isAtelierOpen() && loaded.availableRecipes().count == 6)
    #expect(loaded.levelUp == nil && loaded.unseenAchievements == old.unseenAchievements)
}

@Test func refermerLeDuoNeFusionneQueSiLeJoueurVientDeDirePret() {
    var press = AtelierPress()
    var fused = press.closed(now: 0)
    #expect(!fused, "téléphone refermé pour le ranger : rien ne se passe")
    press.arm(now: 1_000, seconds: catalog.atelier.readySeconds)
    #expect(press.isReady(now: 1_000 + catalog.atelier.readySeconds * 1000))
    #expect(!press.isReady(now: 1_001 + catalog.atelier.readySeconds * 1000), "passé le délai, il faut reconfirmer")
    fused = press.closed(now: 5_000)
    #expect(fused)
    fused = press.closed(now: 5_100)
    #expect(!fused, "une seule fusion")
    press.arm(now: 6_000, seconds: 20)
    press.disarm()
    fused = press.closed(now: 6_500)
    #expect(!fused, "une perle retirée, ou l'écran quitté")
    press.arm(now: 7_000, seconds: 20)
    fused = press.closed(now: 40_000)
    #expect(!fused, "trop tard")
}

@Test func recettesEtMetauxEnAnglais() {
    let english = catalog.localized("en")
    #expect(english.recipe("rivage")?.name == "“Shoreline” necklace")
    #expect(english.metal("or-rose")?.name == "Rose gold")
    #expect(english.atelier.recipes.map(\.level) == catalog.atelier.recipes.map(\.level))
    #expect(english.achievement("cinq-etoiles")?.title == "Master setter")
    for chapter in ["carnet", "etabli"] {
        #expect(english.chapters.first { $0.id == chapter }?.paragraphs.count == catalog.chapters.first { $0.id == chapter }?.paragraphs.count)
    }
}

@Test func lesCreationsSeTrientParEtoilesRecentesOuValeur() throws {
    var player = crafter(level: 12)
    let cracked = player.add("white", .C, cracked: true, value: 900)
    let fine = player.add("white", .S, value: 50)
    let made = [player.craft("premiere-lueur", serials: [cracked], now: 1_000), player.craft("premiere-lueur", serials: [fine], now: 2_000)]
    let first = try #require(made[0]), second = try #require(made[1])
    #expect(second.stars > first.stars && first.value > second.value)
    #expect(player.creations(sortedBy: .rarity).map(\.serial) == [second.serial, first.serial])
    #expect(player.creations(sortedBy: .recent).map(\.serial) == [second.serial, first.serial])
    #expect(player.creations(sortedBy: .value).map(\.serial) == [first.serial, second.serial])
}
