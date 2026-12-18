import SwiftUI

struct CocktailPhoto: View {
    let url: URL?

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                Theme.accent.opacity(0.12).overlay {
                    Image(systemName: "wineglass").foregroundStyle(Theme.accent)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
