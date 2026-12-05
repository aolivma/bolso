import Foundation

public enum TextNormalizer {
    /// Normaliza para busca: sem acentos, sem diferença de caixa e sem diferença de largura.
    public static func normalize(_ text: String) -> String {
        text.folding(
            options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive],
            locale: Locale(identifier: "pt_BR")
        )
    }

    /// Prévia curta usada na listagem (o texto integral permanece no banco).
    public static func preview(_ text: String, maxLength: Int = 300) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > maxLength else { return trimmed }
        return String(trimmed.prefix(maxLength)) + CoreStrings.Clip.previewEllipsis
    }

    /// Escapa curingas de LIKE para que a busca seja literal.
    public static func escapeLike(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "%", with: "\\%")
            .replacingOccurrences(of: "_", with: "\\_")
    }
}
