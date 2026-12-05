import SwiftUI

struct EmptyStateView: View {
    let searching: Bool
    let favoritesOnly: Bool

    var body: some View {
        VStack(spacing: Theme.Layout.emptyStateSpacing) {
            Image(systemName: icon)
                .font(Theme.Typography.emptyIcon)
                .foregroundStyle(Theme.Colors.tertiaryText)

            Text(UIStrings.EmptyState.title(searching: searching, favoritesOnly: favoritesOnly))
                .font(Theme.Typography.emptyTitle)
                .foregroundStyle(Theme.Colors.secondaryText)

            Text(UIStrings.EmptyState.subtitle(searching: searching, favoritesOnly: favoritesOnly))
                .font(Theme.Typography.emptySubtitle)
                .foregroundStyle(Theme.Colors.tertiaryText)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.Layout.emptyStatePadding)
    }

    private var icon: String {
        if searching { return Theme.Icons.search }
        if favoritesOnly { return Theme.Icons.favoriteOutline }
        return Theme.Icons.emptyDefault
    }
}
