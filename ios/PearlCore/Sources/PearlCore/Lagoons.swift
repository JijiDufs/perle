// Les lagons (miroir de src/core/lagoons.ts, docs/lagons.md). Chaque lagon pose sa série de 7 perles sur les cases de
// la Crique : même table de chances partout, seules les perles et l'album de trouvailles changent. On change de lagon
// entre deux huîtres, gratuitement ; chaque lagon garde son huître posée, tirée une fois (invariant 5) ; la garantie
// est commune à tous les lagons.

/// Un lagon et sa série de perles.
public struct Lagoon: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public internal(set) var name: String
    public internal(set) var description: String
    /// Les 7 perles, dans l'ordre des cases de la Crique (blanche, rosée, baroque, noire, dorée, géante, maudite).
    public let pearls: [String]
    /// Albums de trouvailles qui tombent ici.
    public let albums: [String]
    /// Niveau où le lagon s'ouvre.
    public let level: Int
    /// Marques rares possibles sur ses perles.
    public let marks: Bool
    /// Le voleur du lagon (même règle partout) : « fish » ou « octopus », sa photo `thief-<voleur>.png` et ses textes.
    public let thief: String
}

/// Le voyage d'un lagon à l'autre (`APP_LAGOONS`, src/core/appEconomy.ts).
public struct LagoonTravel: Codable, Sendable, Equatable {
    /// Gerbe de bulles du changement de lagon (ms, en tout).
    public let bubblesMs: Double
    /// Première traversée en barque vers un lagon (ms).
    public let firstVoyageMs: Double
}

extension Catalog {
    /// La Crique : le lagon de départ, celui de la table de tirage.
    public var homeLagoon: Lagoon { lagoons[0] }

    public func lagoon(_ id: String) -> Lagoon {
        lagoons.first { $0.id == id } ?? homeLagoon
    }

    /// Le lagon d'une perle (sa série) ; nil pour l'huître vide.
    public func lagoon(ofPearl pearlId: String) -> Lagoon? {
        lagoons.first { $0.pearls.contains(pearlId) }
    }

    /// Les perles d'un lagon, dans l'ordre des cases.
    public func pearls(in lagoon: Lagoon) -> [PearlType] {
        lagoon.pearls.map(pearl)
    }

    /// Les trouvailles qui tombent dans un lagon.
    public func finds(in lagoon: Lagoon) -> [FindType] {
        finds.filter { lagoon.albums.contains($0.album) }
    }

    /// La perle de ce lagon sur la case d'une perle de la Crique (l'huître vide reste vide).
    public func pearlId(onSlot slotId: String, in lagoon: Lagoon) -> String {
        guard let index = homeLagoon.pearls.firstIndex(of: slotId), index < lagoon.pearls.count else { return slotId }
        return lagoon.pearls[index]
    }
}

/// Crée l'huître d'un lagon : la case est tirée sur la table de la Crique, puis prend la perle du lagon ; ses traits
/// sont ceux de cette perle. Une trouvaille vient des albums du lagon.
public func createOyster(_ drawState: DrawState, _ rng: Rng, _ tuning: Tuning, lagoon: Lagoon, catalog: Catalog = .shared)
    -> (oyster: Oyster, drawState: DrawState)
{
    let draw = drawPearl(drawState, rng, tuning, lagoon: lagoon, catalog: catalog)
    if let find = draw.find {
        return (Oyster(pearlId: "empty", sizeMm: 0, findId: find.id, traits: nil), draw.state)
    }
    let pearlId = catalog.pearlId(onSlot: draw.pearl.id, in: lagoon)
    return (oysterWith(pearlId, rng, markChance: lagoon.marks ? tuning.pearlMarkChance : 0, catalog: catalog), draw.state)
}

extension PlayerState {
    /// Le lagon est ouvert : son niveau est atteint, après le tutoriel (la Crique l'est toujours).
    public func isLagoonOpen(_ id: String, catalog: Catalog = .shared) -> Bool {
        let lagoon = catalog.lagoon(id)
        guard lagoon.id != catalog.homeLagoon.id else { return true }
        return !isInTutorial(catalog: catalog) && catalog.levelProgress(reputation: reputation).level >= lagoon.level
    }

    /// Jamais visité : ni le lagon en cours, ni une huître qui l'y attend (la première traversée se fait en barque).
    public func isFirstVisit(_ id: String) -> Bool {
        id != lagoon && parkedOysters[id] == nil
    }

    /// Part pêcher dans un autre lagon : l'huître posée reste dans celui qu'on quitte, on retrouve celle qui attendait
    /// dans le nouveau (ou on en tire une, la première fois). Si la garantie est due, l'huître qui attendait sans perle
    /// dorée ou mieux est retirée : la garantie affichée vaut dans tous les lagons. Faux si le lagon n'est pas ouvert.
    public mutating func travel(to id: String, rng: Rng, tuning: Tuning, catalog: Catalog = .shared) -> Bool {
        guard id != lagoon, catalog.lagoons.contains(where: { $0.id == id }), isLagoonOpen(id, catalog: catalog) else { return false }
        parkedOysters[lagoon] = oyster
        lagoon = id
        let pityDue = openedSinceGolden >= tuning.pityThreshold
        if let waiting = parkedOysters.removeValue(forKey: id),
           !pityDue || (waiting.findId == nil && catalog.pearl(waiting.pearlId).goldenOrBetter) {
            oyster = waiting
        } else {
            drawNextOyster(rng: rng, tuning: tuning, catalog: catalog)
        }
        return true
    }

    /// Pose une nouvelle huître dans le lagon en cours. La garantie compte les huîtres ouvertes (`openedSinceGolden`),
    /// pas celles qui attendent dans un autre lagon : la tirer sur `drawState` (qui les compte) trahirait leur contenu.
    mutating func drawNextOyster(rng: Rng, tuning: Tuning, catalog: Catalog) {
        let next = nextOyster(oystersOpened: oystersOpened, DrawState(sinceGoldenOrBetter: openedSinceGolden), rng, tuning,
                              lagoon: catalog.lagoon(lagoon), catalog: catalog)
        oyster = next.oyster
        drawState = next.drawState
    }
}
