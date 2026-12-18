import SwiftUI

struct CocktailList: View {
    @Environment(\.locale) private var locale
    let drinks: [Cocktail]

    var body: some View {
        List(drinks) { drink in
            NavigationLink {
                CocktailDetailView(drink: drink)
            } label: {
                HStack(spacing: 16) {
                    CocktailPhoto(url: drink.photo)
                        .frame(width: 70, height: 70)
                    Text(locale.language.languageCode == "uk" ? RecipeTranslator.shared.display(drink.name) : drink.name)
                        .font(.headline)
                        .task(id: locale.identifier) {
                            if locale.language.languageCode == "uk" {
                                await RecipeTranslator.shared.prepare(drink.name)
                            }
                        }
                }
            }
        }
    }
}
