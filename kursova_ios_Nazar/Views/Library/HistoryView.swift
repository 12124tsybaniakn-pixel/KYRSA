import SwiftUI

struct HistoryView: View {
    @Environment(HistoryStore.self) private var history
    @State private var confirming = false

    var body: some View {
        NavigationStack {
            CocktailList(drinks: history.drinks)
                .overlay {
                    if history.drinks.isEmpty {
                        ContentUnavailableView("Історія порожня", systemImage: "clock",
                            description: Text("Тут з’являться останні 20 переглянутих рецептів."))
                    }
                }
                .navigationTitle("Історія")
                .toolbar {
                    Button("Очистити", systemImage: "trash") { confirming = true }
                        .disabled(history.drinks.isEmpty)
                }
                .confirmationDialog("Очистити історію?", isPresented: $confirming, titleVisibility: .visible) {
                    Button("Очистити", role: .destructive) { history.clear() }
                    Button("Скасувати", role: .cancel) {}
                }
        }
    }
}
