import Foundation

enum RecipeVocabulary {
    static let ingredients = [
        "Mint": "М’ята", "Lime": "Лайм", "Lime juice": "Сік лайма",
        "Lemon": "Лимон", "Lemon juice": "Лимонний сік", "Ice": "Лід",
        "Rum": "Ром", "Light rum": "Світлий ром", "Dark rum": "Темний ром",
        "White rum": "Білий ром", "Vodka": "Горілка", "Gin": "Джин",
        "Tequila": "Текіла", "Whiskey": "Віскі", "Bourbon": "Бурбон",
        "Sugar": "Цукор", "Sugar syrup": "Цукровий сироп", "Honey": "Мед",
        "Orange": "Апельсин", "Orange juice": "Апельсиновий сік",
        "Pineapple": "Ананас", "Pineapple juice": "Ананасовий сік",
        "Cranberry juice": "Журавлинний сік", "Tomato juice": "Томатний сік",
        "Grapefruit juice": "Грейпфрутовий сік", "Apple juice": "Яблучний сік",
        "Strawberries": "Полуниця", "Banana": "Банан", "Apple": "Яблуко",
        "Cherry": "Вишня", "Coconut milk": "Кокосове молоко", "Milk": "Молоко",
        "Cream": "Вершки", "Coffee": "Кава", "Tea": "Чай", "Chocolate": "Шоколад",
        "Water": "Вода", "Soda water": "Газована вода", "Club soda": "Содова",
        "Tonic water": "Тонік", "Ginger ale": "Імбирний ель", "Ginger": "Імбир",
        "Beer": "Пиво", "Champagne": "Шампанське", "Red wine": "Червоне вино",
        "White wine": "Біле вино", "Brandy": "Бренді", "Cognac": "Коньяк",
        "Grenadine": "Гренадин", "Triple sec": "Трипл сек", "Kahlua": "Калуа",
        "Salt": "Сіль", "Cinnamon": "Кориця", "Egg white": "Яєчний білок",
        "Cucumber": "Огірок", "Basil": "Базилік", "Amaretto": "Амарето",
        "Dry Vermouth": "Сухий вермут", "Sweet Vermouth": "Солодкий вермут",
        "Blue Curacao": "Блю Кюрасао", "Coca-Cola": "Кока-кола"
    ]

    private static func normalized(_ text: String) -> String {
        text.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    static func lookup(_ text: String) -> String? {
        let key = normalized(text)
        if let alias = ["лаймовийсік": "Lime juice", "сіклимона": "Lemon juice",
            "сікапельсина": "Orange juice", "мяти": "Mint", "лайма": "Lime",
            "полуниці": "Strawberries", "кола": "Coca-Cola"][key] {
            return alias
        }
        return ingredients.first { normalized($0.value) == key }?.key
    }

    static func display(_ text: String) -> String {
        return ingredients.first { $0.key.caseInsensitiveCompare(text) == .orderedSame }?.value ?? RecipeTranslator.shared.display(text)
    }

    static func measure(_ text: String) -> String {
        let units = ["oz": "унц.", "cl": "сл", "ml": "мл", "tsp": "ч. л.", "tblsp": "ст. л.",
                     "cup": "скл.", "cups": "скл.", "dash": "крапля", "g": "г", "part": "частина",
                     "parts": "частини", "leaves": "листків", "slice": "скибочка"]
        let local = text.split(separator: " ").map { units[$0.lowercased()] ?? String($0) }.joined(separator: " ")
        return local == text ? RecipeTranslator.shared.display(text) : local
    }
}
