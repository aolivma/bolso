import Foundation
import Combine
import BolsoCore

@MainActor
final class ClipboardViewModel: ObservableObject {
    static let historyLimitOptions = [500, 1_000, 2_000, 5_000]

    @Published private(set) var items: [ClipItemSummary] = []
    @Published private(set) var totalCount = 0
    @Published var searchText: String = "" {
        didSet { scheduleReload() }
    }
    @Published var filter: ItemFilter = .all {
        didSet { reload() }
    }
    @Published var favoritesOnly: Bool = false {
        didSet { reload() }
    }
    @Published private(set) var isPaused: Bool
    @Published private(set) var historyLimit: Int
    @Published private(set) var launchAtLogin: Bool

    @Published var taggingItem: ClipItemSummary?
    @Published var tagSelection: Set<String> = []
    @Published var allTags: [String] = []

    @Published var errorMessage: String?
    @Published var showClearConfirmation = false
    @Published private(set) var presentationID = UUID()

    let store: ClipStore
    private let settings: AppSettings
    private let monitor: PasteboardMonitor
    private var cancellables = Set<AnyCancellable>()
    private var reloadWorkItem: DispatchWorkItem?

    init(store: ClipStore, settings: AppSettings, monitor: PasteboardMonitor) {
        self.store = store
        self.settings = settings
        self.monitor = monitor
        self.isPaused = settings.isPaused
        self.historyLimit = settings.historyLimit
        self.launchAtLogin = settings.launchAtLogin

        NotificationCenter.default.publisher(for: .clipStoreDidChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.reload() }
            .store(in: &cancellables)
    }

    func prepareForPresentation() {
        presentationID = UUID()
        isPaused = settings.isPaused
        historyLimit = settings.historyLimit
        launchAtLogin = settings.launchAtLogin
        allTags = (try? store.allTags()) ?? []
        reload()
    }

    func reload() {
        do {
            items = try store.summaries(
                filter: filter,
                query: searchText,
                favoritesOnly: favoritesOnly
            )
            totalCount = try store.count()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func scheduleReload() {
        reloadWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.reload()
        }
        reloadWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: workItem)
    }

    // MARK: - Ações nos itens

    @discardableResult
    func copy(_ item: ClipItemSummary) -> Bool {
        do {
            guard let content = try store.content(for: item.id) else { return false }

            switch content {
            case .text(let text):
                ClipboardWriter.write(text: text)
            case .image(let fileName):
                let url = store.imageURL(for: fileName)
                let data = try Data(contentsOf: url)
                ClipboardWriter.write(imageData: data)
            }

            monitor.markCurrentChangeCountHandled()
            try store.touch(id: item.id)
            return true
        } catch {
            errorMessage = "Não foi possível copiar o item: \(error.localizedDescription)"
            return false
        }
    }

    func toggleFavorite(_ item: ClipItemSummary) {
        do {
            try store.setFavorite(!item.isFavorite, for: item.id)
            reload()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ item: ClipItemSummary) {
        do {
            try store.delete(id: item.id)
            reload()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Etiquetas

    func beginTagging(_ item: ClipItemSummary) {
        taggingItem = item
        tagSelection = Set((try? store.tags(for: item.id)) ?? [])
        allTags = (try? store.allTags()) ?? []
    }

    func addTagToSelection(_ name: String) {
        let trimmed = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !trimmed.isEmpty else { return }

        tagSelection.insert(trimmed)
        if !allTags.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            allTags.append(trimmed)
            allTags.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        }
    }

    func removeTagFromSelection(_ name: String) {
        tagSelection = tagSelection.filter { $0.caseInsensitiveCompare(name) != .orderedSame }
    }

    func saveTags() {
        guard let item = taggingItem else { return }
        do {
            try store.setTags(Array(tagSelection), for: item.id)
            taggingItem = nil
            reload()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Configurações

    func togglePause() {
        settings.setPaused(!settings.isPaused)
        isPaused = settings.isPaused
    }

    func setHistoryLimit(_ value: Int) {
        settings.setHistoryLimit(value)
        historyLimit = settings.historyLimit
        do {
            try store.setHistoryLimit(settings.historyLimit)
        } catch {
            errorMessage = error.localizedDescription
        }
        reload()
    }

    func toggleLaunchAtLogin() {
        let shouldEnable = !settings.launchAtLogin
        do {
            try LoginItemManager.setEnabled(shouldEnable)
            settings.refreshLaunchAtLogin()
            launchAtLogin = settings.launchAtLogin

            if shouldEnable && !settings.launchAtLogin {
                errorMessage = "O macOS pode exigir aprovação em Ajustes do Sistema > Geral > Itens de Login."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearHistory() {
        do {
            try store.clearHistory(keepingFavorites: true)
            reload()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
