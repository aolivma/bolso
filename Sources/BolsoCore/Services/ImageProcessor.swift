import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum ImageProcessor {
    public static let maxInputBytes = 50 * 1024 * 1024
    public static let maxThumbnailPixelSize = 800

    /// Decodifica qualquer formato suportado pelo ImageIO, normaliza para PNG e gera a miniatura.
    public static func process(_ data: Data) -> ProcessedImage? {
        guard !data.isEmpty, data.count <= maxInputBytes else { return nil }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        guard let pngData = encodePNG(image) else { return nil }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxThumbnailPixelSize
        ]

        let thumbnailImage = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) ?? image
        guard let thumbnailData = encodePNG(thumbnailImage) else { return nil }

        return ProcessedImage(
            pngData: pngData,
            thumbnail: thumbnailData,
            width: image.width,
            height: image.height
        )
    }

    private static func encodePNG(_ image: CGImage) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            return nil
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }
}
