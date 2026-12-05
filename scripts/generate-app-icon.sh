#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

RESOURCES="$ROOT/Resources"
ICONSET="$RESOURCES/AppIcon.iconset"
ICNS="$RESOURCES/AppIcon.icns"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP" "$ICONSET"' EXIT

rm -rf "$ICONSET"
mkdir -p "$ICONSET"

# O desenho vem sempre de Sources/Bolso/UI/PocketIcon.swift para não duplicar a geometria.
cat > "$TMP/main.swift" <<'SWIFT'
import AppKit

let iconsetPath = CommandLine.arguments[1]
let iconsetURL = URL(fileURLWithPath: iconsetPath, isDirectory: true)

func makeBitmap(size: Int) -> NSBitmapImageRep {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("Não foi possível criar o bitmap de \(size) px")
    }
    return rep
}

func draw(_ image: NSImage, into rep: NSBitmapImageRep, size: Int) {
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current?.imageInterpolation = .high
    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    image.draw(in: rect)
    NSGraphicsContext.restoreGraphicsState()
}

let masterSize = 1024
let masterRep = makeBitmap(size: masterSize)
draw(PocketIcon.appIconImage(size: CGFloat(masterSize)), into: masterRep, size: masterSize)

guard let masterCG = masterRep.cgImage else {
    fatalError("Não foi possível renderizar o ícone mestre")
}
let master = NSImage(cgImage: masterCG, size: NSSize(width: masterSize, height: masterSize))

let entries: [(name: String, size: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for entry in entries {
    let rep = makeBitmap(size: entry.size)
    draw(master, into: rep, size: entry.size)

    guard let data = rep.representation(using: .png, properties: [:]) else {
        fatalError("Não foi possível gerar PNG de \(entry.size) px")
    }
    try data.write(to: iconsetURL.appendingPathComponent(entry.name))
}
SWIFT

swiftc -O -o "$TMP/generate-app-icon" \
    "$ROOT/Sources/Bolso/UI/PocketIcon.swift" \
    "$TMP/main.swift"

"$TMP/generate-app-icon" "$ICONSET"

/usr/bin/iconutil -c icns "$ICONSET" -o "$ICNS"
echo "Ícone gerado em: $ICNS"
