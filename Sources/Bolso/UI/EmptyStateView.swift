import SwiftUI

struct EmptyStateView: View {
    let searching: Bool
    let favoritesOnly: Bool

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)

            Text(subtitle)
                .font(.system(size: 10.5))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
    }

    private var icon: String {
        if searching { return "magnifyingglass" }
        if favoritesOnly { return "star" }
        return "doc.on.clipboard"
    }

    private var title: String {
        if searching { return "Nada encontrado" }
        if favoritesOnly { return "Nenhum favorito ainda" }
        return "Nenhum item ainda"
    }

    private var subtitle: String {
        if searching { return "Tente outros termos ou remova os filtros." }
        if favoritesOnly { return "Use o botão direito em um item para favoritar." }
        return "Copie textos ou imagens em qualquer aplicativo."
    }
}
