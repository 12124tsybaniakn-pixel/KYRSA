import SwiftUI

struct CocktailDetailView: View {
    let drink: Cocktail
    @Environment(\.locale) private var locale
    private let translator = RecipeTranslator.shared
    private var ukrainian: Bool { locale.language.languageCode == "uk" }
    @State private var details: Cocktail?
    @State private var failed = false
    @State private var saving = false
    @State private var notice: LocalizedStringResource?

    @Environment(HistoryStore.self) private var history
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CocktailPhoto(url: drink.photo)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 420)
                    .frame(maxWidth: .infinity)
                if let url = drink.photo {
                    Button("Зберегти фото", systemImage: "square.and.arrow.down") {
                        Task {
                            saving = true
                            notice = await PhotoService.save(url)
                            saving = false
                        }
                    }
                    .disabled(saving)
                }
                if let details {
                    Text("Інгредієнти").font(.title2.bold())
                    ForEach(details.ingredients) { item in
                        HStack {
                            Text(ukrainian ? RecipeVocabulary.display(item.name) : item.name)
                            Spacer()
                            if let amount = item.measure {
                                Text(ukrainian ? RecipeVocabulary.measure(amount) : amount).foregroundStyle(Theme.secondaryText)
                            }
                        }
                        Divider()
                    }
                    Text("Приготування").font(.title2.bold())
                    if let instructions = details.instructions {
                        Text(ukrainian ? translator.display(instructions) : instructions)
                            .lineSpacing(4)
                            .textSelection(.enabled)
                    } else {
                        Text("Інструкція відсутня")
                    }
                    Text("TheCocktailDB").font(.caption).foregroundStyle(Theme.secondaryText)
                } else if failed {
                    Button("Не вдалося завантажити рецепт. Повторити") {
                        Task { await load() }
                    }
                } else {
                    ProgressView()
                }
            }
            .padding()
        }
        .navigationTitle(ukrainian ? translator.display(drink.name) : drink.name)
        .task { await load() }
        .task(id: ukrainian ? details?.id : nil) {
            guard ukrainian, let details else { return }
            await translator.prepare(details.name)
            if let instructions = details.instructions { await translator.prepare(instructions) }
            for item in details.ingredients {
                if RecipeVocabulary.display(item.name) == item.name {
                    await translator.prepare(item.name)
                }
                if let amount = item.measure, amount.contains(where: \.isLetter),
                   RecipeVocabulary.measure(amount) == amount {
                    await translator.prepare(amount)
                }
            }
        }
        .toolbar {
            if let details {
                ShareLink(item: details.shareText(ukrainian: ukrainian, translation: details.instructions.map { translator.display($0) })) {
                    Label("Поділитися рецептом", systemImage: "square.and.arrow.up")
                }
                let selected = favorites.contains(drink)
                Button(selected ? "Видалити з улюблених" : "Додати до улюблених",
                       systemImage: selected ? "heart.fill" : "heart") {
                    do {
                        try favorites.toggle(details)
                    } catch {
                        notice = "Не вдалося зберегти зміни."
                    }
                }
            }
        }
        .alert(Text(notice ?? ""), isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK") { notice = nil }
        }
    }

    private func load() async {
        failed = false
        if !drink.ingredients.isEmpty {
            details = drink
        } else if details == nil {
            details = try? await CocktailAPI.fetch("lookup", key: "i", value: drink.id).first
        }
        guard !Task.isCancelled else { return }
        if let details {
            history.record(details)
        } else {
            failed = true
        }
    }
}
