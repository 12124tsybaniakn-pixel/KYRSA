import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        NavigationStack {
            CocktailList(drinks: favorites.drinks)
                .overlay {
                    if favorites.drinks.isEmpty {
                        ContentUnavailableView("Улюблених ще немає", systemImage: "heart",
                            description: Text("Натисніть серце в рецепті, щоб зберегти його."))
                    }
                }
                .navigationTitle("Мої улюблені коктейлі")
        }
    }
}
