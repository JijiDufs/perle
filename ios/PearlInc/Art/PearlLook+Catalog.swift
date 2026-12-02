import PearlCore

extension PearlLook {
    /// La perle d'une huître ou d'une carte, avec ses traits.
    init(_ pearl: PearlType, traits: PearlTraits?, catalog: Catalog) {
        self.init(id: pearl.id, color: pearl.color, glow: pearl.glow, shape: traits?.shape, overtone: traits?.overtone,
                  overtoneColor: traits.flatMap { catalog.overtones[$0.overtone]?.color }, mark: traits?.mark, seed: traits?.seed ?? 0.5)
    }

}

extension CreationArt.Look {
    /// Une création sertie, avec les perles qu'elle a prises.
    init(_ card: CraftedCard, catalog: Catalog) {
        let recipe = catalog.recipe(card.recipeId)
        self.init(recipeId: card.recipeId, type: recipe?.type ?? "bague", metal: catalog.metal(card.metal)?.color ?? "#d9dde2",
                  pearls: card.pearls.map { PearlLook(catalog.pearl($0.pearlId), traits: $0.traits, catalog: catalog) },
                  cracked: card.pearls.map(\.cracked))
    }

    /// Une recette sur l'établi : les perles posées, et la perle type de la recette aux emplacements encore vides.
    init(_ recipe: Recipe, cards: [PearlCard?], catalog: Catalog) {
        let model = PearlLook(catalog.pearl(recipe.pearl ?? "white"), traits: nil, catalog: catalog)
        self.init(recipeId: recipe.id, type: recipe.type, metal: catalog.metal(recipe.metal)?.color ?? "#d9dde2",
                  pearls: cards.map { card in card.map { PearlLook(catalog.pearl($0.pearlId), traits: $0.traits, catalog: catalog) } ?? model },
                  cracked: cards.map { $0?.cracked ?? false })
    }
}
