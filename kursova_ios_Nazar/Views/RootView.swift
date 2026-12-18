import SwiftUI

struct RootView: View {
    @AppStorage(AppSettings.languageKey) private var language = AppSettings.defaultLanguage
    @State private var favorites = FavoritesStore()

    @State private var history = HistoryStore()

    var body: some View {
        TabView {
            DiscoverView()
                .tabItem { Label("Головна", systemImage: "house") }
            SearchView()
                .tabItem { Label("Пошук", systemImage: "magnifyingglass") }
            FavoritesView()
                .tabItem { Label("Улюблені", systemImage: "heart") }
            HistoryView()
                .tabItem { Label("Історія", systemImage: "clock") }
        }
        .environment(history)
        .environment(\.locale, Locale(identifier: language))
        .environment(favorites)
        .tint(Theme.accent)
    }
}

#Preview {
    RootView()
}
