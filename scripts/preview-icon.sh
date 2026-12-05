#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

OUT="${1:-$ROOT/dist/icon}"
mkdir -p "$OUT"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/main.swift" <<'SWIFT'
import AppKit

let outputDirectory = CommandLine.arguments[1]

func writePNG(_ image: NSImage, to path: String, background: NSColor? = nil) {
    let size = image.size
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(size.width),
        pixelsHigh: Int(size.height),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("Não foi possível criar o bitmap")
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    if let background {
        background.setFill()
        NSRect(origin: .zero, size: size).fill()
    }
    image.draw(in: NSRect(origin: .zero, size: size))
    NSGraphicsContext.restoreGraphicsState()

    guard let data = bitmap.representation(using: .png, properties: [:]) else {
        fatalError("Não foi possível gerar o PNG")
    }
    let path = "\(outputDirectory)/\(path).png"
    try! data.write(to: URL(fileURLWithPath: path))
    print(path)
}

writePNG(PocketIcon.appIconImage(size: 1024), to: "bolso-app-1024")

// O ícone da barra é template (preto puro); desenha sobre branco para visualizar.
writePNG(
    PocketIcon.menuBarImage(size: 512),
    to: "bolso-menubar-512",
    background: .white
)

// Tamanho real usado na barra de menus, ampliado para inspeção.
writePNG(
    PocketIcon.menuBarImage(size: PocketIcon.pointSize),
    to: "bolso-menubar-18",
    background: .white
)
SWIFT

swiftc -O -o "$TMP/preview-icon" \
    "$ROOT/Sources/Bolso/UI/PocketIcon.swift" \
    "$TMP/main.swift"

"$TMP/preview-icon" "$OUT"
