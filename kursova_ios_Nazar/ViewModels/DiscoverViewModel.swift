import Foundation
import Observation

@MainActor @Observable
final class DiscoverViewModel {
    enum Collection: CaseIterable, Identifiable {
        case citrus, mint, cocktail, ordinary, alcoholic, alcoholFree

        var title: LocalizedStringResource {
            switch self {
            case .citrus: "З лаймом"
            case .mint: "З м’ятою"
            case .cocktail: "Коктейлі"
            case .ordinary: "Класичні напої"
            case .alcoholic: "Алкогольні"
            case .alcoholFree: "Безалкогольні"
            }
        }

        var id: Self { self }

        var filter: (key: String, value: String) {
            switch self {
            case .citrus: ("i", "Lime")
            case .mint: ("i", "Mint")
            case .cocktail: ("c", "Cocktail")
            case .ordinary: ("c", "Ordinary_Drink")
            case .alcoholic: ("a", "Alcoholic")
            case .alcoholFree: ("a", "Non_Alcoholic")
            }
        }
    }

    var selection = Collection.citrus
    private(set) var drinks: [Cocktail] = []
    private(set) var loading = true
    private(set) var failed = false

    func load() async {
        let filter = selection.filter
        loading = true
        failed = false
        drinks = []
        do {
            let results = try await CocktailAPI.fetch("filter", key: filter.key, value: filter.value)
            try Task.checkCancellation()
            drinks = results
        } catch {
            guard !Task.isCancelled else { return }
            failed = true
        }
        loading = false
    }
}
