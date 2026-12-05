import Foundation

/// Centraliza os textos exibidos ao usuário que pertencem ao núcleo do app.
public enum CoreStrings {
    public enum Errors {
        public static let unknown = "erro desconhecido"
        public static let invalidConnection = "conexão inválida"
        public static let tagNotFoundAfterInsert = "Etiqueta não encontrada após inserção."

        public static func openDatabase(_ message: String) -> String {
            "Não foi possível abrir o banco: \(message)"
        }

        public static func prepareQuery(_ message: String) -> String {
            "Não foi possível preparar a consulta: \(message)"
        }

        public static func executeQuery(_ message: String) -> String {
            "Erro ao executar consulta: \(message)"
        }

        public static func database(_ message: String) -> String {
            "Erro no banco: \(message)"
        }
    }

    public enum Pasteboard {
        public static let monitoringReason = "Monitorar a área de transferência"
    }

    public enum Clip {
        public static let imageSearchKeyword = "imagem"
        public static let previewEllipsis = "…"

        public static func imagePreview(width: Int, height: Int) -> String {
            "Imagem \(width) × \(height)"
        }
    }

    public enum Dates {
        public static let todayPrefix = "hoje"
        public static let yesterdayPrefix = "ontem"
        public static let atConnector = "às"
        public static let timeFormat = "HH:mm"
        public static let dayMonthFormat = "dd/MM"
        public static let fullDateFormat = "dd/MM/yyyy"
        public static let tooltipDateFormat = "dd/MM/yyyy '\(atConnector)' HH:mm:ss"
    }
}
