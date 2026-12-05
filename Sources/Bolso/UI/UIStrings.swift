import Foundation
import BolsoCore

/// Centraliza os textos exibidos na interface do app.
enum UIStrings {
    enum App {
        static let name = "Bolso"
        static let menuBarAccessibilityDescription = "Bolso"
        static let menuBarTooltip = "Bolso — gerenciador de área de transferência"
        static let startupFailureTitle = "Não foi possível iniciar o Bolso"
        static let quitButton = "Sair"
    }

    enum Header {
        static let appName = "BOLSO"
        static let separator = "·"
        static let title = "RECENTES"
        static let favoritesHelp = "Mostrar apenas favoritos"
        static let infoHelp = "Sobre o Bolso"
        static let settingsHelp = "Configurações"
    }

    enum Menu {
        static let open = "Abrir Bolso"
        static let pause = "Pausar captura"
        static let resume = "Retomar captura"
        static let launchAtLogin = "Iniciar com o sistema"
        static let historyLimit = "Limite do histórico"
        static let clearHistory = "Limpar histórico…"
        static let about = "Sobre o Bolso"
        static let quit = "Sair do Bolso"

        static func historyLimitOption(_ limit: Int) -> String {
            "\(limit) itens"
        }
    }

    enum Search {
        static let placeholder = "Pesquisar textos e etiquetas…"
    }

    enum Filters {
        static let all = "Tudo"
        static let images = "Imagens"
        static let texts = "Textos"

        static func title(for filter: ItemFilter) -> String {
            switch filter {
            case .all: return all
            case .images: return images
            case .texts: return texts
            }
        }
    }

    enum Row {
        static let emptyPreview = "(vazio)"
        static let copy = "Copiar"
        static let favorite = "Favoritar"
        static let unfavorite = "Remover dos favoritos"
        static let tag = "Etiquetar…"
        static let delete = "Excluir"

        static func source(_ app: String) -> String {
            "· \(app)"
        }

        static func moreTags(_ count: Int) -> String {
            "+\(count)"
        }

        static func imageDimensions(width: Int, height: Int) -> String {
            "\(width)×\(height)"
        }
    }

    enum EmptyState {
        static let searchTitle = "Nada encontrado"
        static let searchSubtitle = "Tente outros termos ou remova os filtros."
        static let favoritesTitle = "Nenhum favorito ainda"
        static let favoritesSubtitle = "Use o botão direito em um item para favoritar."
        static let defaultTitle = "Nenhum item ainda"
        static let defaultSubtitle = "Copie textos ou imagens em qualquer aplicativo."

        static func title(searching: Bool, favoritesOnly: Bool) -> String {
            if searching { return searchTitle }
            if favoritesOnly { return favoritesTitle }
            return defaultTitle
        }

        static func subtitle(searching: Bool, favoritesOnly: Bool) -> String {
            if searching { return searchSubtitle }
            if favoritesOnly { return favoritesSubtitle }
            return defaultSubtitle
        }
    }

    enum TagEditor {
        static let title = "Etiquetar"
        static let newTagPlaceholder = "Nova etiqueta"
        static let add = "Adicionar"
        static let cancel = "Cancelar"
        static let save = "Salvar"
        static let empty = "Nenhuma etiqueta ainda. Crie a primeira acima."
    }

    enum Confirmation {
        static let clearHistoryTitle = "Limpar histórico?"
        static let clearHistoryAction = "Limpar não favoritos"
        static let cancel = "Cancelar"
        static let clearHistoryMessage = "Os itens favoritos serão mantidos."
    }

    enum Footer {
        static let paused = "Captura pausada"

        static func totalItems(_ count: Int) -> String {
            "\(count) itens no histórico"
        }

        static func filteredItems(_ visible: Int, total: Int) -> String {
            "\(visible) de \(total) itens"
        }

        static func historyLimit(_ limit: Int) -> String {
            "limite \(limit)"
        }
    }

    enum About {
        static let windowTitle = "Sobre o Bolso"
        static let tagline = "Gerenciador de área de transferência para macOS"
        static let summary = "Captura textos e imagens copiados em qualquer aplicativo e mantém tudo organizado, com busca, filtros, favoritos e etiquetas."
        static let highlights = [
            "Captura automática de textos e imagens",
            "Histórico com busca, filtros, favoritos e etiquetas",
            "Funciona 100% no seu computador"
        ]
        static let privacy = "Nenhum dado sai do computador. Sem conta, telemetria ou acesso à rede."
        static let developer = "Desenvolvedora: Amanda Oliveira de Lima"
        static let copyright = "© 2026 Bolso"
        static let close = "Fechar"
    }

    enum Alerts {
        static let title = App.name
        static let ok = "OK"
    }

    enum Errors {
        static let loginApproval = "O macOS pode exigir aprovação em Ajustes do Sistema > Geral > Itens de Login."

        static func copyFailed(_ description: String) -> String {
            "Não foi possível copiar o item: \(description)"
        }
    }
}
