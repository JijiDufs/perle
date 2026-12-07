// Le moteur Swift doit donner exactement les mêmes résultats que le moteur TypeScript.
// Les cas de référence (parity.json) sont produits par tests/ios-export.test.ts.
import Foundation
import Testing
@testable import PearlCore

private struct Parity: Decodable {
    struct ExpectedOyster: Decodable {
        let pearlId: String
        let sizeMm: Double
        let findId: String?
        let traits: PearlTraits?
        let sinceGoldenOrBetter: Int
    }
    struct Opening: Decodable {
        let name: String
        let crackProtected: Bool
        let samples: [OpeningSample]
        let events: [[String]]
        let phase: String
        let cracked: Bool
        let lustre: Lustre?
    }
    struct ThumbAngle: Decodable {
        let distance: Double
        let angle: Double
    }
    let rngSeed: UInt32
    let rngValues: [Double]
    let oysterSeed: UInt32
    let oysters: [ExpectedOyster]
    let tutorialSeed: UInt32
    let tutorialOysters: [ExpectedOyster]
    let openings: [Opening]
    let thumbAngles: [ThumbAngle]
    struct Value: Decodable {
        let pearlId: String
        let sizeMm: Double
        let cracked: Bool
        let traits: PearlTraits?
        let value: Double
    }
    let values: [Value]
    struct Login: Decodable {
        let day: String
        let lastClaimDay: String?
        let calendarIndex: Int
        let streak: Int
        let bestStreak: Int
        let jokerUsedDay: String?
    }
    let logins: [Login]
    let xpToNextLevels: [Int]
    struct Progress: Decodable {
        let xp: Double
        let level: Int
        let into: Int
        let needed: Int
    }
    let levelProgress: [Progress]
    struct Reputation: Decodable {
        let kind: String
        let pearlId: String?
        let lustre: Lustre?
        let cracked: Bool?
        let tier: Int?
        let discovery: Bool
        let reputation: Int
    }
    let reputations: [Reputation]
    struct SortableCard: Decodable {
        let serial: Int
        let pearlId: String
        let value: Double
    }
    struct Sorted: Decodable {
        let sort: String
        let serials: [Int]
    }
    struct RarityRank: Decodable {
        let pearlId: String
        let rank: Int
    }
    let collectionCards: [SortableCard]
    let cardSorts: [Sorted]
    let rarityRanks: [RarityRank]
}

private let parity: Parity = {
    let url = Bundle.module.url(forResource: "parity", withExtension: "json")!
    return try! JSONDecoder().decode(Parity.self, from: Data(contentsOf: url))
}()

private let tuning = Catalog.shared.tuning

@Test func generateurAGraine() {
    let rng = seededRng(parity.rngSeed)
    #expect(parity.rngValues.map { _ in rng() } == parity.rngValues)
}

@Test func catalogueComplet() {
    let catalog = Catalog.shared
    #expect(catalog.pearls.count == 8)
    #expect(abs(catalog.pearls.reduce(0) { $0 + $1.probability } + catalog.findProbability - 1) < 1e-9)
    #expect(catalog.finds(in: catalog.homeLagoon).count == 25, "les trouvailles de la Crique, comme la webapp")
}

@Test func memesHuitresQueLeWeb() {
    let rng = seededRng(parity.oysterSeed)
    var state = DrawState.initial
    for (index, expected) in parity.oysters.enumerated() {
        let result = createOyster(state, rng, tuning)
        state = result.drawState
        let oyster = result.oyster
        #expect(oyster.pearlId == expected.pearlId, "huître \(index)")
        #expect(oyster.sizeMm == expected.sizeMm, "huître \(index)")
        #expect(oyster.findId == expected.findId, "huître \(index)")
        #expect(oyster.traits == expected.traits, "huître \(index)")
        #expect(state.sinceGoldenOrBetter == expected.sinceGoldenOrBetter, "huître \(index)")
    }
}

@Test func memesPremieresHuitresQueLeWeb() {
    let rng = seededRng(parity.tutorialSeed)
    var player = PlayerState.new(rng, tuning, now: 0)
    for (index, expected) in parity.tutorialOysters.enumerated() {
        let oyster = player.oyster
        #expect(oyster.pearlId == expected.pearlId, "huître \(index)")
        #expect(oyster.sizeMm == expected.sizeMm, "huître \(index)")
        #expect(oyster.findId == expected.findId, "huître \(index)")
        #expect(oyster.traits == expected.traits, "huître \(index)")
        #expect(player.drawState.sinceGoldenOrBetter == expected.sinceGoldenOrBetter, "huître \(index)")
        _ = player.reveal(lustre: .B, cracked: false, now: 0, rng: rng, tuning: tuning)
    }
}

@Test func memeCalendrierQueLeWeb() {
    let economy = Catalog.shared.economy
    var login = LoginState.initial
    for expected in parity.logins {
        login.claim(day: expected.day, calendarLength: economy.calendar.count, jokerDays: economy.calendarJokerDays)
        #expect(login == LoginState(lastClaimDay: expected.lastClaimDay, calendarIndex: expected.calendarIndex, streak: expected.streak,
                                    bestStreak: expected.bestStreak, jokerUsedDay: expected.jokerUsedDay), "\(expected.day)")
    }
}

@Test func memesOuverturesQueLeWeb() {
    for opening in parity.openings {
        let engine = OpeningEngine(tuning: tuning, crackProtected: opening.crackProtected)
        let events = opening.samples.map { engine.push($0).map(\.type) }
        #expect(events == opening.events, "\(opening.name)")
        #expect(engine.phase.rawValue == opening.phase, "\(opening.name)")
        #expect(engine.cracked == opening.cracked, "\(opening.name)")
        #expect(engine.lustre == opening.lustre, "\(opening.name)")
    }
}

@Test func memeGesteDuPouceQueLeWeb() {
    for expected in parity.thumbAngles {
        #expect(thumbDistanceToAngle(expected.distance, tuning) == expected.angle, "distance \(expected.distance)")
    }
}

@Test func memesValeursQueLeWeb() {
    for expected in parity.values {
        #expect(pearlValue(expected.pearlId, sizeMm: expected.sizeMm, cracked: expected.cracked, traits: expected.traits) == expected.value)
    }
}

@Test func memesNiveauxQueLeWeb() {
    let catalog = Catalog.shared
    #expect(parity.xpToNextLevels == (1...parity.xpToNextLevels.count).map { catalog.xpToNext($0) })
    for expected in parity.levelProgress {
        let progress = catalog.levelProgress(reputation: Int(min(expected.xp, Double(Int32.max))))
        #expect(progress == LevelProgress(level: expected.level, into: expected.into, needed: expected.needed), "réputation \(expected.xp)")
    }
}

@Test func memeReputationQueLeWeb() {
    let catalog = Catalog.shared
    for expected in parity.reputations {
        let reputation = expected.kind == "find"
            ? catalog.reputationForFind(tier: expected.tier!, discovery: expected.discovery)
            : catalog.reputationForPearl(expected.pearlId!, lustre: expected.lustre!, cracked: expected.cracked!, discovery: expected.discovery)
        #expect(reputation == expected.reputation, "\(expected)")
    }
}

@Test func memeTriDeLaCollectionQueLeWeb() {
    let catalog = Catalog.shared
    for expected in parity.rarityRanks {
        #expect(catalog.rarityRank(expected.pearlId) == expected.rank, "\(expected.pearlId)")
    }
    let cards = parity.collectionCards.map {
        PearlCard(serial: $0.serial, pearlId: $0.pearlId, sizeMm: 0, value: $0.value, lustre: .B, cracked: false, foundAt: 0, traits: nil)
    }
    for expected in parity.cardSorts {
        #expect(catalog.sortCards(cards, CardSort(rawValue: expected.sort)!).map(\.serial) == expected.serials, "\(expected.sort)")
    }
}

@Test func ouvrirCreeLaCarteEtTireLaSuivante() {
    let rng = seededRng(7)
    var player = PlayerState.new(rng, tuning, now: 0)
    let first = player.oyster
    let reveal = player.reveal(lustre: .A, cracked: false, now: 0, rng: rng, tuning: tuning)
    #expect(player.nextSerial == 2)
    #expect(player.oystersOpened == 1)
    switch reveal {
    case .pearl(let card): #expect(card.pearlId == first.pearlId && card.serial == 1)
    case .find(let card, _): #expect(card.findId == first.findId)
    case .empty: #expect(first.pearlId == "empty")
    }
}

@Test func relacherPendantLaResistanceReferme() {
    let engine = OpeningEngine(tuning: tuning)
    engine.push(OpeningSample(angle: 5, time: 0))
    #expect(engine.phase == .resisting)
    engine.release()
    #expect(engine.phase == .closed)
    #expect(engine.angle == 0)
}
