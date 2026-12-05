import Foundation

/// Resultado do processamento de uma imagem: PNG normalizado, miniatura e dimensões.
public struct ProcessedImage: Sendable {
    public let pngData: Data
    public let thumbnail: Data
    public let width: Int
    public let height: Int

    public init(pngData: Data, thumbnail: Data, width: Int, height: Int) {
        self.pngData = pngData
        self.thumbnail = thumbnail
        self.width = width
        self.height = height
    }
}
