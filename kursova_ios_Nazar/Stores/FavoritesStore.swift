import Foundation
import Observation

@MainActor @Observable
final class FavoritesStore {
    private let key = "favoriteRecipes"
    private(set) var drinks: [Cocktail] = []

    init() {
        if let data = UserDefaults.standard.data(forKey: key) {
            drinks = (try? JSONDecoder().decode([Cocktail].self, from: data)) ?? []
        }
    }

    func contains(_ drink: Cocktail) -> Bool {
        drinks.contains { $0.id == drink.id }
    }

    func toggle(_ drink: Cocktail) throws {
        let updated = contains(drink) ? drinks.filter { $0.id != drink.id } : [drink] + drinks
        UserDefaults.standard.set(try JSONEncoder().encode(updated), forKey: key)
        drinks = updated
    }
}
