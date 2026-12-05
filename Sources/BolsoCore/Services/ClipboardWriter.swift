import AppKit

public enum ClipboardWriter {
    @discardableResult
    public static func write(text: String) -> Int {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        return pasteboard.changeCount
    }

    @discardableResult
    public static func write(imageData: Data) -> Int {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setData(imageData, forType: .png)

        if let representation = NSBitmapImageRep(data: imageData),
           let tiff = representation.tiffRepresentation {
            pasteboard.setData(tiff, forType: .tiff)
        }
        return pasteboard.changeCount
    }
}
