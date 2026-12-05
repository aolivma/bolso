import SwiftUI
import BolsoCore

struct ClipboardPopoverView: View {
    @ObservedObject var viewModel: ClipboardViewModel
    let onShowAbout: () -> Void
    let onClose: () -> Void

    @FocusState private var searchFocused: Bool

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                searchBar
                filterBar
                Divider()

                if viewModel.items.isEmpty {
                    EmptyStateView(
                        searching: !viewModel.searchText.isEmpty,
                        favoritesOnly: viewModel.favoritesOnly
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    itemList
                }

                Divider()
                footer
            }
            .frame(
                width: Theme.Layout.popoverWidth,
                height: Theme.Layout.popoverHeight
            )
            .background(Theme.Colors.windowBackground)

            if let item = viewModel.taggingItem {
                TagEditorOverlay(
                    item: item,
                    allTags: viewModel.allTags,
                    selection: viewModel.tagSelection,
                    onAdd: viewModel.addTagToSelection,
                    onRemove: viewModel.removeTagFromSelection,
                    onSave: viewModel.saveTags,
                    onCancel: { viewModel.taggingItem = nil }
                )
            }
        }
        .onAppear {
            viewModel.prepareForPresentation()
            focusSearch()
        }
        .onChange(of: viewModel.presentationID) { _ in
            focusSearch()
        }
        .confirmationDialog(
            UIStrings.Confirmation.clearHistoryTitle,
            isPresented: $viewModel.showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button(UIStrings.Confirmation.clearHistoryAction, role: .destructive) {
                viewModel.clearHistory()
            }
            Button(UIStrings.Confirmation.cancel, role: .cancel) {}
        } message: {
            Text(UIStrings.Confirmation.clearHistoryMessage)
        }
        .alert(
            UIStrings.Alerts.title,
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { newValue in
                    if !newValue { viewModel.errorMessage = nil }
                }
            )
        ) {
            Button(UIStrings.Alerts.ok, role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Cabeçalho

    private func focusSearch() {
        // O popover pode ainda não ser a janela-chave no primeiro ciclo.
        DispatchQueue.main.async {
            searchFocused = true
        }
    }

    private var header: some View {
        HStack(spacing: Theme.Layout.headerSpacing) {
            title

            Spacer()

            Button {
                viewModel.favoritesOnly.toggle()
            } label: {
                Image(systemName: viewModel.favoritesOnly ? Theme.Icons.favoriteFilled : Theme.Icons.favoriteOutline)
                    .font(Theme.Typography.headerIcon)
                    .foregroundStyle(viewModel.favoritesOnly ? Theme.Colors.favorite : Theme.Colors.secondaryText)
            }
            .buttonStyle(.plain)
            .help(UIStrings.Header.favoritesHelp)

            aboutButton

            settingsMenu
        }
        .padding(.horizontal, Theme.Layout.contentHorizontalPadding)
        .padding(.top, Theme.Layout.headerTopPadding)
        .padding(.bottom, Theme.Layout.headerBottomPadding)
    }

    private var title: some View {
        HStack(spacing: 6) {
            Text(UIStrings.Header.appName)
                .font(Theme.Typography.headerBrand)
                .foregroundStyle(Theme.Colors.primaryText)

            Text(UIStrings.Header.separator)
                .font(Theme.Typography.headerTitle)
                .foregroundStyle(Theme.Colors.tertiaryText)

            Text(UIStrings.Header.title)
                .font(Theme.Typography.headerTitle)
                .tracking(Theme.Layout.headerTitleTracking)
                .foregroundStyle(Theme.Colors.secondaryText)
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(UIStrings.App.name) — \(UIStrings.Header.title)")
    }

    private var aboutButton: some View {
        Button(action: onShowAbout) {
            Image(systemName: Theme.Icons.info)
                .font(Theme.Typography.headerIcon)
                .foregroundStyle(Theme.Colors.secondaryText)
        }
        .buttonStyle(.plain)
        .help(UIStrings.Header.infoHelp)
        .accessibilityLabel(UIStrings.Header.infoHelp)
    }

    private var settingsMenu: some View {
        Menu {
            Button {} label: {
                Text(AppInfo.settingsMenuTitle)
            }
            .disabled(true)

            Divider()

            Button {
                viewModel.togglePause()
            } label: {
                Label(
                    viewModel.isPaused ? UIStrings.Menu.resume : UIStrings.Menu.pause,
                    systemImage: viewModel.isPaused ? Theme.Icons.resume : Theme.Icons.pause
                )
            }

            Button {
                viewModel.toggleLaunchAtLogin()
            } label: {
                Label(
                    UIStrings.Menu.launchAtLogin,
                    systemImage: viewModel.launchAtLogin ? Theme.Icons.checkCircleFilled : Theme.Icons.circle
                )
            }

            Menu(UIStrings.Menu.historyLimit) {
                ForEach(ClipboardViewModel.historyLimitOptions, id: \.self) { limit in
                    Button {
                        viewModel.setHistoryLimit(limit)
                    } label: {
                        if viewModel.historyLimit == limit {
                            Label(
                                UIStrings.Menu.historyLimitOption(limit),
                                systemImage: Theme.Icons.check
                            )
                        } else {
                            Text(UIStrings.Menu.historyLimitOption(limit))
                        }
                    }
                }
            }

            Divider()

            Button(UIStrings.Menu.clearHistory) {
                viewModel.showClearConfirmation = true
            }

            Divider()

            Button {
                onShowAbout()
            } label: {
                Label(UIStrings.Menu.about, systemImage: Theme.Icons.info)
            }

            Divider()

            Button(UIStrings.Menu.quit) {
                NSApp.terminate(nil)
            }
        } label: {
            Image(systemName: Theme.Icons.settings)
                .font(Theme.Typography.headerIcon)
                .foregroundStyle(Theme.Colors.secondaryText)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(UIStrings.Header.settingsHelp)
    }

    // MARK: - Busca e filtros

    private var searchBar: some View {
        HStack(spacing: Theme.Layout.searchSpacing) {
            Image(systemName: Theme.Icons.search)
                .font(Theme.Typography.searchIcon)
                .foregroundStyle(Theme.Colors.secondaryText)

            TextField(UIStrings.Search.placeholder, text: $viewModel.searchText)
                .textFieldStyle(.plain)
                .font(Theme.Typography.searchField)
                .focused($searchFocused)

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: Theme.Icons.clearSearch)
                        .foregroundStyle(Theme.Colors.tertiaryText)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Theme.Layout.searchHorizontalPadding)
        .frame(height: Theme.Layout.searchHeight)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.searchCornerRadius)
                .fill(Theme.Colors.controlBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.searchCornerRadius)
                .strokeBorder(Theme.Colors.searchBorder)
        )
        .padding(.horizontal, Theme.Layout.contentHorizontalPadding)
    }

    private var filterBar: some View {
        HStack(spacing: Theme.Layout.filterSpacing) {
            ForEach(ItemFilter.allCases) { filter in
                Button {
                    viewModel.filter = filter
                } label: {
                    Text(UIStrings.Filters.title(for: filter))
                        .font(Theme.Typography.filterLabel)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Layout.filterButtonVerticalPadding)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Layout.filterCornerRadius)
                                .fill(
                                    viewModel.filter == filter
                                        ? Theme.Colors.filterSelectedBackground
                                        : Theme.Colors.clear
                                )
                        )
                        .foregroundStyle(
                            viewModel.filter == filter
                                ? Theme.Colors.accent
                                : Theme.Colors.secondaryText
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Theme.Layout.contentHorizontalPadding)
        .padding(.vertical, Theme.Layout.filterBarVerticalPadding)
    }

    // MARK: - Lista

    private var itemList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.items) { item in
                    ClipRowView(
                        item: item,
                        onCopy: {
                            if viewModel.copy(item) { onClose() }
                        },
                        onToggleFavorite: { viewModel.toggleFavorite(item) },
                        onTag: { viewModel.beginTagging(item) },
                        onDelete: { viewModel.delete(item) }
                    )

                    Divider()
                        .padding(.leading, Theme.Layout.rowDividerLeadingInset)
                }
            }
            .padding(.bottom, Theme.Layout.listBottomPadding)
        }
    }

    private var footer: some View {
        HStack(spacing: Theme.Layout.footerSpacing) {
            Text(
                viewModel.items.count == viewModel.totalCount
                    ? UIStrings.Footer.totalItems(viewModel.totalCount)
                    : UIStrings.Footer.filteredItems(viewModel.items.count, total: viewModel.totalCount)
            )
            .font(Theme.Typography.footer)
            .foregroundStyle(Theme.Colors.tertiaryText)

            if viewModel.isPaused {
                Label(UIStrings.Footer.paused, systemImage: Theme.Icons.pausedIndicator)
                    .font(Theme.Typography.footer)
                    .foregroundStyle(Theme.Colors.paused)
            }

            Spacer()

            Text(UIStrings.Footer.historyLimit(viewModel.historyLimit))
                .font(Theme.Typography.footer)
                .foregroundStyle(Theme.Colors.tertiaryText)
        }
        .padding(.horizontal, Theme.Layout.contentHorizontalPadding)
        .padding(.vertical, Theme.Layout.footerVerticalPadding)
    }
}
