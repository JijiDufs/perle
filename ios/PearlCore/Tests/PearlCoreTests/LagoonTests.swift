// Les lagons : mêmes chances partout, chaque lagon garde son huître, garantie commune et tenue (docs/lagons.md).
import Foundation
import Testing
@testable import PearlCore

private let catalog = Catalog.shared
private let tuning = catalog.tuning
private let garden = catalog.lagoon("jardin")

/// Une partie finie du tutoriel, au niveau voulu.
private func player(level: Int) -> PlayerState {
    var player = PlayerState.new(seededRng(5), tuning, now: 0)
    player.oystersOpened = catalog.tutorialPearls.count
    player.reputation = (1..<level).reduce(0) { $0 + catalog.xpToNext($1) }
    player.rewardedLevel = level
    return player
}

@Test func leJardinPoseSesPerlesSurLesCasesDeLaCrique() {
    // Même graine : la même case tombe dans les deux lagons, seule la perle change (une graine par huître : la
    // marque rare de la Crique tire un nombre de plus).
    var a = DrawState.initial, b = DrawState.initial
    for seed in 0..<600 {
        let x = createOyster(a, seededRng(UInt32(seed)), tuning), y = createOyster(b, seededRng(UInt32(seed)), tuning, lagoon: garden)
        a = x.drawState
        b = y.drawState
        #expect(x.drawState == y.drawState)
        if let find = y.oyster.findId {
            #expect(garden.albums.contains(catalog.find(find).album), "\(find)")
            #expect(x.oyster.findId != nil)
        } else if y.oyster.pearlId == "empty" {
            #expect(x.oyster.pearlId == "empty")
        } else {
            let slot = try! #require(catalog.homeLagoon.pearls.firstIndex(of: x.oyster.pearlId))
            #expect(garden.pearls[slot] == y.oyster.pearlId)
            #expect(y.oyster.traits?.mark == nil, "pas de marque rare sur les formes du Jardin")
            let shapes = catalog.shapeWeights[y.oyster.pearlId]!.map(\.id)
            #expect(shapes.contains(y.oyster.traits!.shape))
        }
    }
    // Probabilités : les mêmes cases, et 5 % de trouvailles dans les deux lagons.
    let findTotal = { (lagoon: Lagoon) in (1...5).reduce(0) { $0 + catalog.findChance(tier: $1, lagoon: lagoon) } }
    #expect(abs(findTotal(garden) - catalog.findProbability) < 1e-9)
    #expect(abs(findTotal(catalog.homeLagoon) - catalog.findProbability) < 1e-9)
    #expect(catalog.finds(in: catalog.homeLagoon).allSatisfy { $0.album != "herbier" })
    #expect(catalog.finds(in: garden).allSatisfy { $0.album != "port" })
}

@Test func leJardinSOuvreAuNiveau15() {
    #expect(garden.level == 15)
    #expect(!player(level: 14).isLagoonOpen("jardin"))
    #expect(player(level: 15).isLagoonOpen("jardin"))
    var tutorial = PlayerState.new(seededRng(1), tuning, now: 0)
    tutorial.reputation = 100_000
    #expect(!tutorial.isLagoonOpen("jardin"), "jamais pendant le tutoriel")
    var locked = player(level: 14)
    let moved1 = locked.travel(to: "jardin", rng: seededRng(2), tuning: tuning)
    #expect(!moved1)
    #expect(locked.lagoon == "crique")
}

@Test func chaqueLagonGardeSonHuitre() {
    var p = player(level: 15)
    let rng = seededRng(9)
    let crique = p.oyster
    #expect(p.isFirstVisit("jardin"))
    let moved2 = p.travel(to: "jardin", rng: rng, tuning: tuning)
    #expect(moved2)
    let jardin = p.oyster
    #expect(p.lagoon == "jardin" && !p.isFirstVisit("jardin"))
    #expect(jardin.findId != nil || jardin.pearlId == "empty" || garden.pearls.contains(jardin.pearlId))
    // Aller-retour : on retrouve chaque huître, aucun tirage de plus, la garantie affichée ne bouge pas.
    let serial = p.nextSerial, shown = p.guaranteeIn(tuning: tuning)
    for _ in 0..<3 {
        let moved3 = p.travel(to: "crique", rng: rng, tuning: tuning)
        #expect(moved3)
        #expect(p.oyster == crique)
        let moved4 = p.travel(to: "jardin", rng: rng, tuning: tuning)
        #expect(moved4)
        #expect(p.oyster == jardin)
    }
    #expect(p.nextSerial == serial && p.guaranteeIn(tuning: tuning) == shown)
    let moved5 = p.travel(to: "jardin", rng: rng, tuning: tuning)
    #expect(!moved5, "déjà là")
    // Ouvrir au Jardin pose la suivante au Jardin ; l'huître de la Crique attend toujours.
    _ = p.reveal(lustre: .A, cracked: false, now: 1, rng: rng, tuning: tuning)
    #expect(p.oyster.findId != nil || p.oyster.pearlId == "empty" || garden.pearls.contains(p.oyster.pearlId))
    #expect(p.parkedOysters["crique"] == crique)
}

@Test func laGarantieTientDansTousLesLagons() {
    // 25 huîtres ouvertes sans perle dorée : la prochaine qu'on ouvre en est une, même celle qui attendait ailleurs.
    var p = player(level: 15)
    let rng = seededRng(11)
    _ = p.travel(to: "jardin", rng: rng, tuning: tuning)
    p.parkedOysters["crique"] = oysterWith("white", rng)
    p.openedSinceGolden = tuning.pityThreshold
    #expect(p.guaranteeIn(tuning: tuning) == 1)
    let moved6 = p.travel(to: "crique", rng: rng, tuning: tuning)
    #expect(moved6)
    #expect(p.oyster.findId == nil && catalog.pearl(p.oyster.pearlId).goldenOrBetter)
    #expect(catalog.homeLagoon.pearls.contains(p.oyster.pearlId))
    // Une huître déjà dorée qui attendait n'est pas retirée.
    let golden = p.oyster
    _ = p.travel(to: "jardin", rng: rng, tuning: tuning)
    _ = p.travel(to: "crique", rng: rng, tuning: tuning)
    #expect(p.oyster == golden)
}

@Test func unePartieDAvantLesLagonsSeChargeSansRienPerdre() throws {
    let old = player(level: 18)
    var raw = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
    raw.removeValue(forKey: "lagoon")
    raw.removeValue(forKey: "parkedOysters")
    let loaded = try JSONDecoder().decode(PlayerState.self, from: JSONSerialization.data(withJSONObject: raw))
    #expect(loaded == old, "rien de perdu")
    #expect(loaded.lagoon == "crique" && loaded.parkedOysters.isEmpty)
    // Déjà au-dessus du niveau : le Jardin est là d'emblée, sans fenêtre ; la lettre de la barque l'attend.
    #expect(loaded.isLagoonOpen("jardin") && loaded.isFirstVisit("jardin"))
    #expect(loaded.unreadChapters().map(\.id).contains("barque"))
    #expect(loaded.levelUp == nil && loaded.achievementCatchUp == nil)
}

@Test func lesSuccesDuJardinComptentSaSerie() {
    var p = player(level: 15)
    func add(_ id: String) {
        p.pearlCards.append(PearlCard(serial: p.nextSerial, pearlId: id, sizeMm: 6, value: 10, lustre: .B, cracked: false, foundAt: 0,
                                      traits: PearlTraits(shape: catalog.shapeWeights[id]![0].id, overtone: catalog.overtoneWeights[id]![0].id, mark: nil, seed: 0.5)))
        p.nextSerial += 1
    }
    for id in ["white", "rose", "baroque", "black", "golden", "bubble", "pollen"] { add(id) }
    let five = try! #require(catalog.achievement("jardin-cinq")), crique = try! #require(catalog.achievement("crique-complete"))
    #expect(p.progress(of: five).done == 2)
    #expect(p.progress(of: crique).done == 5, "les perles du Jardin ne comptent pas pour la Crique")
    for id in ["seagrape", "urchin", "jelly"] { add(id) }
    #expect(p.progress(of: five).done == 5)
    // Les formes du Jardin ne remplissent pas « Six formes » (les formes de la Crique).
    #expect(p.progress(of: try! #require(catalog.achievement("six-formes"))).done <= 2)
}
