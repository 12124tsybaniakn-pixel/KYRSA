import SwiftUI

struct DiscoverView: View {
    @AppStorage(AppSettings.languageKey) private var language = AppSettings.defaultLanguage
    @State private var model = DiscoverViewModel()
    @State private var retry = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                NavigationLink {
                    RandomCocktailView()
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "dice").font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text("Випадковий коктейль").font(.headline)
                            Text("Відкрийте новий рецепт").font(.subheadline)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding(20)
                    .foregroundStyle(Theme.onSunset)
                    .background(Theme.sunset, in: RoundedRectangle(cornerRadius: 22))
                }
                .buttonStyle(.plain)
                .padding(.horizontal)

                HStack {
                    Text("Добірки").font(.title2.bold())
                    Spacer()
                    Picker("Добірка", selection: $model.selection) {
                        ForEach(DiscoverViewModel.Collection.allCases) { collection in
                            Text(collection.title).tag(collection)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }
                .padding(.horizontal)

                CocktailList(drinks: model.drinks)
                    .overlay {
                        if model.loading {
                            ProgressView()
                        } else if model.failed {
                            ContentUnavailableView {
                                Label("Добірка недоступна", systemImage: "wifi.exclamationmark")
                            } actions: {
                                Button("Повторити") { retry.toggle() }
                            }
                        } else if model.drinks.isEmpty {
                            ContentUnavailableView("Немає рецептів", systemImage: "wineglass")
                        }
                    }
            }
            .navigationTitle("Коктейлі")
            .toolbar {
                Menu {
                    Picker("Мова", selection: $language) {
                        Text(verbatim: "Українська").tag("uk")
                        Text(verbatim: "English").tag("en")
                    }
                } label: {
                    Label("Мова", systemImage: "globe")
                }
            }
            .task(id: model.selection) { await model.load() }
            .id(retry)
        }
    }
}
