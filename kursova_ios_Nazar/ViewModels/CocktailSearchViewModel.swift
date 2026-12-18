import Foundation
import Observation

@MainActor @Observable
final class CocktailSearchViewModel {
    struct Request: Equatable {
        var query = ""
        var byIngredient = false
    }

    var request = Request()
    private(set) var results: [Cocktail] = []
    private(set) var loading = false
    private(set) var message: LocalizedStringResource = "Пошук"

    func search() async {
        let input = request
        let term = input.query.trimmingCharacters(in: .whitespacesAndNewlines)
        results = []
        loading = false
        guard !term.isEmpty else {
            message = input.byIngredient ? "Введіть інгредієнт, наприклад м’ята" : "Введіть назву, наприклад Мохіто"
            return
        }
        loading = true
        defer { if !Task.isCancelled { loading = false } }
        do {
            try await Task.sleep(for: .milliseconds(400))
            let query = await RecipeTranslator.shared.searchTerm(term, ingredient: input.byIngredient)
            try Task.checkCancellation()
            let drinks = try await CocktailAPI.fetch(input.byIngredient ? "filter" : "search",
                                                     key: input.byIngredient ? "i" : "s",
                                                     value: query)
            try Task.checkCancellation()
            results = drinks
            message = "Нічого не знайдено. Спробуйте іншу назву або англійський варіант."
        } catch {
            if !Task.isCancelled { message = "Не вдалося виконати пошук. Перевірте з’єднання." }
        }
    }
}
