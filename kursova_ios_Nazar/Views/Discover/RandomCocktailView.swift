import SwiftUI

struct RandomCocktailView: View {
    @State private var drink: Cocktail?
    @State private var failed = false
    @State private var requestID = UUID()

    var body: some View {
        Group {
            if let drink {
                CocktailDetailView(drink: drink)
                    .id(drink.id)
            } else if failed {
                ContentUnavailableView("Не вдалося отримати рецепт", systemImage: "wifi.exclamationmark")
            } else {
                ProgressView("Обираємо коктейль…")
            }
        }
        .toolbar {
            Button("Обрати інший коктейль", systemImage: "dice") {
                drink = nil
                failed = false
                requestID = UUID()
            }
            .disabled(drink == nil && !failed)
        }
        .task(id: requestID) {
            let result = try? await CocktailAPI.fetch("random").first
            guard !Task.isCancelled else { return }
            drink = result
            failed = result == nil
        }
    }
}
