import Foundation

public enum ItemKind: String, Codable, CaseIterable, Sendable {
    case text
    case image
}

public enum ItemFilter: String, CaseIterable, Identifiable, Sendable {
    case all
    case images
    case texts

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .all: return "Tudo"
        case .images: return "Imagens"
        case .texts: return "Textos"
        }
    }

    public var kind: ItemKind? {
        switch self {
        case .all: return nil
        case .images: return .image
        case .texts: return .text
        }
    }
}

/// Dados necessários para desenhar uma linha da lista.
public struct ClipItemSummary: Identifiable, Equatable, Sendable {
    public let id: Int64
    public let kind: ItemKind
    public let preview: String
    public let imageFileName: String?
    public let thumbnail: Data?
    public let imageWidth: Int
    public let imageHeight: Int
    public let byteSize: Int
    public let isFavorite: Bool
    public let sourceApp: String?
    public let createdAt: Date
    public let updatedAt: Date
    public let tags: [String]

    public init(
        id: Int64,
        kind: ItemKind,
        preview: String,
        imageFileName: String?,
        thumbnail: Data?,
        imageWidth: Int,
        imageHeight: Int,
        byteSize: Int,
        isFavorite: Bool,
        sourceApp: String?,
        createdAt: Date,
        updatedAt: Date,
        tags: [String]
    ) {
        self.id = id
        self.kind = kind
        self.preview = preview
        self.imageFileName = imageFileName
        self.thumbnail = thumbnail
        self.imageWidth = imageWidth
        self.imageHeight = imageHeight
        self.byteSize = byteSize
        self.isFavorite = isFavorite
        self.sourceApp = sourceApp
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.tags = tags
    }
}

/// Conteúdo integral, carregado apenas quando o item é copiado.
public enum ClipContent: Equatable, Sendable {
    case text(String)
    case image(fileName: String)
}
