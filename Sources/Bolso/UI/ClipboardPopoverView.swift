import SwiftUI
import BolsoCore

struct ClipboardPopoverView: View {
    @ObservedObject var viewModel: ClipboardViewModel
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
            .frame(width: 400, height: 600)
            .background(Color(nsColor: .windowBackgroundColor))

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
            "Limpar histórico?",
            isPresented: $viewModel.showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Limpar não favoritos", role: .destructive) {
                viewModel.clearHistory()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Os itens favoritos serão mantidos.")
        }
        .alert(
            "Bolso",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { newValue in
                    if !newValue { viewModel.errorMessage = nil }
                }
            )
        ) {
            Button("OK", role: .cancel) {}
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
        HStack(spacing: 10) {
            Text("RECENTES")
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.7)
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                viewModel.favoritesOnly.toggle()
            } label: {
                Image(systemName: viewModel.favoritesOnly ? "star.fill" : "star")
                    .font(.system(size: 13))
                    .foregroundStyle(viewModel.favoritesOnly ? Color.yellow : Color.secondary)
            }
            .buttonStyle(.plain)
            .help("Mostrar apenas favoritos")

            settingsMenu
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var settingsMenu: some View {
        Menu {
            Button {
                viewModel.togglePause()
            } label: {
                Label(
                    viewModel.isPaused ? "Retomar captura" : "Pausar captura",
                    systemImage: viewModel.isPaused ? "play.circle" : "pause.circle"
                )
            }

            Button {
                viewModel.toggleLaunchAtLogin()
            } label: {
                Label(
                    "Iniciar com o sistema",
                    systemImage: viewModel.launchAtLogin ? "checkmark.circle.fill" : "circle"
                )
            }

            Menu("Limite do histórico") {
                ForEach(ClipboardViewModel.historyLimitOptions, id: \.self) { limit in
                    Button {
                        viewModel.setHistoryLimit(limit)
                    } label: {
                        if viewModel.historyLimit == limit {
                            Label("\(limit) itens", systemImage: "checkmark")
                        } else {
                            Text("\(limit) itens")
                        }
                    }
                }
            }

            Divider()

            Button("Limpar histórico…") {
                viewModel.showClearConfirmation = true
            }

            Divider()

            Button("Sair do Bolso") {
                NSApp.terminate(nil)
            }
        } label: {
            Image(systemName: "gearshape")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Configurações")
    }

    // MARK: - Busca e filtros

    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            TextField("Pesquisar textos e etiquetas…", text: $viewModel.searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .focused($searchFocused)

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 30)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.primary.opacity(0.08))
        )
        .padding(.horizontal, 14)
    }

    private var filterBar: some View {
        HStack(spacing: 6) {
            ForEach(ItemFilter.allCases) { filter in
                Button {
                    viewModel.filter = filter
                } label: {
                    Text(filter.title)
                        .font(.system(size: 11, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    viewModel.filter == filter
                                        ? Color.accentColor.opacity(0.16)
                                        : Color.clear
                                )
                        )
                        .foregroundStyle(
                            viewModel.filter == filter
                                ? Color.accentColor
                                : Color.secondary
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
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
                        .padding(.leading, 58)
                }
            }
            .padding(.bottom, 8)
        }
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Text(
                viewModel.items.count == viewModel.totalCount
                    ? "\(viewModel.totalCount) itens no histórico"
                    : "\(viewModel.items.count) de \(viewModel.totalCount) itens"
            )
            .font(.system(size: 10))
            .foregroundStyle(.tertiary)

            if viewModel.isPaused {
                Label("Captura pausada", systemImage: "pause.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
            }

            Spacer()

            Text("limite \(viewModel.historyLimit)")
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
    }
}
