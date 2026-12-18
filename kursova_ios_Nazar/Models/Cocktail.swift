import Foundation

struct Cocktail: Identifiable, Codable {
    struct Ingredient: Identifiable, Codable {
        let id: Int
        let name: String
        let measure: String?
    }

    let id: String
    let name: String
    let photo: URL?
    let instructions: String?
    let ingredients: [Ingredient]

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        if fields.contains(.id) {
            id = try fields.decode(String.self, forKey: .id)
            name = try fields.decode(String.self, forKey: .name)
            photo = try fields.decodeIfPresent(URL.self, forKey: .photo)
            instructions = try fields.decodeIfPresent(String.self, forKey: .instructions)
            ingredients = try fields.decode([Ingredient].self, forKey: .ingredients)
            return
        }
        let data = try decoder.container(keyedBy: DrinkKey.self)
        id = try data.decode(String.self, forKey: DrinkKey("idDrink"))
        name = try data.decode(String.self, forKey: DrinkKey("strDrink"))
        func value(_ key: String) -> String? {
            guard let text = try? data.decode(String.self, forKey: DrinkKey(key))
                .trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
            return text
        }
        photo = value("strDrinkThumb").flatMap { URL(string: $0) }
        instructions = value("strInstructions")
        ingredients = (1...15).compactMap { slot in
            guard let item = value("strIngredient\(slot)") else { return nil }
            return Ingredient(id: slot, name: item, measure: value("strMeasure\(slot)"))
        }
    }
}

private struct DrinkKey: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }
    init(_ key: String) { stringValue = key }
    init(stringValue: String) { self.init(stringValue) }
    init?(intValue: Int) { return nil }
}

extension Cocktail {
    func shareText(ukrainian: Bool, translation: String?) -> String {
        let items = ingredients.map { item in
            let label = ukrainian ? RecipeVocabulary.display(item.name) : item.name
            let amount = ukrainian ? item.measure.map { RecipeVocabulary.measure($0) } : item.measure
            return [label, amount].compactMap { $0 }.joined(separator: " — ")
        }
        let title = ukrainian ? RecipeTranslator.shared.display(name) : name
        return [title, items.joined(separator: "\n"), ukrainian ? translation ?? instructions : instructions, "TheCocktailDB"]
            .compactMap { $0 }.joined(separator: "\n\n")
    }
}
