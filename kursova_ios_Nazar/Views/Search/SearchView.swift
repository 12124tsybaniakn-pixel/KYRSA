import SwiftUI

struct SearchView: View {
    @State private var model = CocktailSearchViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Пошук", selection: $model.request.byIngredient) {
                    Text("За назвою").tag(false)
                    Text("За інгредієнтом").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                NavigationLink {
                    RandomCocktailView()
                } label: {
                    Label("Випадковий коктейль", systemImage: "dice")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                CocktailList(drinks: model.results)
                    .overlay {
                        if model.loading {
                            ProgressView()
                        } else if model.results.isEmpty {
                            ContentUnavailableView {
                                Label { Text(model.message) } icon: { Image(systemName: "magnifyingglass") }
                            }
                        }
                    }
            }
            .navigationTitle("Коктейлі")
            .searchable(text: $model.request.query, prompt: "Українською або англійською")
            .task(id: model.request) { await model.search() }
        }
    }
}
