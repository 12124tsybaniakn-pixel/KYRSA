import Foundation
import Observation

@MainActor @Observable
final class HistoryStore {
    private let key = "recentRecipes"
    private(set) var drinks: [Cocktail] = []

    init() {
        if let data = UserDefaults.standard.data(forKey: key) {
            drinks = (try? JSONDecoder().decode([Cocktail].self, from: data)) ?? []
        }
    }

    func record(_ drink: Cocktail) {
        guard drinks.first?.id != drink.id else { return }
        drinks = [drink] + drinks.filter { $0.id != drink.id }.prefix(19)
        if let data = try? JSONEncoder().encode(drinks) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func clear() {
        drinks = []
        UserDefaults.standard.removeObject(forKey: key)
    }
}
