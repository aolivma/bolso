import AppKit

/// Desenho vetorial do bolso traseiro de jeans usado na barra de menus e no app.
enum PocketIcon {
    static let pointSize: CGFloat = 18

    /// Ícone monocromático (template) para a barra de menus.
    static func menuBarImage(size: CGFloat = pointSize) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }

            context.setShouldAntialias(true)
            context.setAllowsAntialiasing(true)

            let drawingRect = rect.insetBy(dx: size * 0.035, dy: size * 0.035)

            let outline = pocketPath(in: drawingRect)
            outline.lineWidth = size * 0.064
            outline.lineJoinStyle = .round
            outline.lineCapStyle = .round
            NSColor.black.setStroke()
            outline.stroke()

            // Uma única fileira de costura, legível em 18 pt.
            let stitch = pocketPath(in: drawingRect, inset: 2.5)
            stitch.lineWidth = size * 0.030
            stitch.lineJoinStyle = .round
            stitch.lineCapStyle = .round
            stitch.setLineDash([size * 0.065, size * 0.042], count: 2, phase: 0)
            NSColor.black.setStroke()
            stitch.stroke()

            return true
        }
        image.isTemplate = true
        return image
    }

    /// Ícone colorido usado na janela Sobre, no Finder e no Dock.
    static func appIconImage(size: CGFloat = 512) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }

            context.setShouldAntialias(true)
            context.setAllowsAntialiasing(true)

            let scale = min(rect.width, rect.height) / 1024
            let tileRect = CGRect(
                x: rect.minX + 62 * scale,
                y: rect.minY + 62 * scale,
                width: 900 * scale,
                height: 900 * scale
            )
            let tile = NSBezierPath(roundedRect: tileRect, xRadius: 210 * scale, yRadius: 210 * scale)

            // Sombra sutil para dar profundidade ao ícone no Finder/Dock.
            NSGraphicsContext.saveGraphicsState()
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.32)
            shadow.shadowOffset = NSSize(width: 0, height: -20 * scale)
            shadow.shadowBlurRadius = 48 * scale
            shadow.set()
            NSColor(calibratedRed: 0.10, green: 0.18, blue: 0.28, alpha: 1).setFill()
            tile.fill()
            NSGraphicsContext.restoreGraphicsState()

            let backgroundGradient = NSGradient(colors: [
                NSColor(calibratedRed: 0.31, green: 0.47, blue: 0.64, alpha: 1),
                NSColor(calibratedRed: 0.11, green: 0.22, blue: 0.34, alpha: 1)
            ])
            backgroundGradient?.draw(in: tile, angle: -90)

            drawTwill(
                in: tileRect,
                clippedTo: tile,
                color: NSColor.white,
                alpha: 0.035,
                scale: scale
            )

            let highlight = NSBezierPath(
                roundedRect: tileRect.insetBy(dx: 9 * scale, dy: 9 * scale),
                xRadius: 202 * scale,
                yRadius: 202 * scale
            )
            NSColor.white.withAlphaComponent(0.12).setStroke()
            highlight.lineWidth = 7 * scale
            highlight.stroke()

            let pocketRect = CGRect(
                x: rect.minX + 250 * scale,
                y: rect.minY + 220 * scale,
                width: 524 * scale,
                height: 580 * scale
            )
            let pocket = pocketPath(in: pocketRect)

            // Sombra do bolso sobre o jeans de fundo.
            NSGraphicsContext.saveGraphicsState()
            let pocketShadow = NSShadow()
            pocketShadow.shadowColor = NSColor.black.withAlphaComponent(0.38)
            pocketShadow.shadowOffset = NSSize(width: 0, height: -9 * scale)
            pocketShadow.shadowBlurRadius = 20 * scale
            pocketShadow.set()
            NSColor(calibratedRed: 0.18, green: 0.32, blue: 0.44, alpha: 1).setFill()
            pocket.fill()
            NSGraphicsContext.restoreGraphicsState()

            // Preenchimento do bolso com variação de denim.
            NSGraphicsContext.saveGraphicsState()
            pocket.addClip()
            let pocketGradient = NSGradient(colors: [
                NSColor(calibratedRed: 0.39, green: 0.56, blue: 0.72, alpha: 1),
                NSColor(calibratedRed: 0.19, green: 0.33, blue: 0.46, alpha: 1)
            ])
            pocketGradient?.draw(in: pocketRect, angle: -90)
            drawTwill(
                in: pocketRect,
                clippedTo: pocket,
                color: NSColor.white,
                alpha: 0.040,
                scale: scale
            )
            NSGraphicsContext.restoreGraphicsState()

            // Contorno escuro que separa o bolso do jeans de fundo.
            pocket.lineWidth = 8 * scale
            pocket.lineJoinStyle = .round
            pocket.lineCapStyle = .round
            NSColor(calibratedRed: 0.08, green: 0.16, blue: 0.24, alpha: 0.72).setStroke()
            pocket.stroke()

            // Costura dupla, como no bolso de jeans de referência.
            let threadColor = NSColor(calibratedRed: 0.93, green: 0.86, blue: 0.70, alpha: 1)
            for row in [(inset: CGFloat(1.41), width: CGFloat(9.0), alpha: CGFloat(0.96)),
                        (inset: CGFloat(1.91), width: CGFloat(7.5), alpha: CGFloat(0.78))] {
                let stitch = pocketPath(in: pocketRect, inset: row.inset)
                stitch.lineWidth = row.width * scale
                stitch.lineJoinStyle = .round
                stitch.lineCapStyle = .round
                stitch.setLineDash([20 * scale, 7 * scale], count: 2, phase: 0)
                threadColor.withAlphaComponent(row.alpha).setStroke()
                stitch.stroke()
            }

            // Rebites de cobre nos cantos superiores.
            let rivetRadius = 13 * scale
            for normalizedX in [4.2, 13.8] {
                let center = point(normalizedX, 14.2, in: pocketRect)
                let rivetRect = CGRect(
                    x: center.x - rivetRadius,
                    y: center.y - rivetRadius,
                    width: rivetRadius * 2,
                    height: rivetRadius * 2
                )
                let rivet = NSBezierPath(ovalIn: rivetRect)
                NSColor(calibratedRed: 0.72, green: 0.48, blue: 0.24, alpha: 1).setFill()
                rivet.fill()
                rivet.lineWidth = 3 * scale
                NSColor(calibratedRed: 0.35, green: 0.22, blue: 0.10, alpha: 0.8).setStroke()
                rivet.stroke()

                var shineRect = rivetRect.insetBy(dx: rivetRadius * 0.45, dy: rivetRadius * 0.45)
                shineRect.origin.x -= rivetRadius * 0.15
                shineRect.origin.y += rivetRadius * 0.15
                NSColor.white.withAlphaComponent(0.45).setFill()
                NSBezierPath(ovalIn: shineRect).fill()
            }

            return true
        }
        return image
    }

    // MARK: - Geometria

    private static func pocketPath(in rect: CGRect, inset: CGFloat = 0) -> NSBezierPath {
        let path = NSBezierPath()
        path.move(to: point(2.8, 15.4, in: rect))
        path.curve(
            to: point(15.2, 15.4, in: rect),
            controlPoint1: point(6.5, 15.08, in: rect),
            controlPoint2: point(11.5, 15.08, in: rect)
        )
        path.line(to: point(14.35, 5.35, in: rect))
        path.curve(
            to: point(13.8, 4.35, in: rect),
            controlPoint1: point(14.35, 4.85, in: rect),
            controlPoint2: point(14.05, 4.44, in: rect)
        )
        path.line(to: point(9.0, 2.7, in: rect))
        path.line(to: point(4.2, 4.35, in: rect))
        path.curve(
            to: point(3.65, 5.35, in: rect),
            controlPoint1: point(3.95, 4.44, in: rect),
            controlPoint2: point(3.65, 4.85, in: rect)
        )
        path.close()

        guard inset > 0 else { return path }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let insetX = inset / 18 * rect.width
        let insetY = inset / 18 * rect.height
        let scaleX = (rect.width - insetX * 2) / rect.width
        let scaleY = (rect.height - insetY * 2) / rect.height

        var transform = AffineTransform(translationByX: center.x, byY: center.y)
        transform.scale(x: scaleX, y: scaleY)
        transform.translate(x: -center.x, y: -center.y)
        path.transform(using: transform)
        return path
    }

    private static func drawTwill(
        in rect: CGRect,
        clippedTo clipPath: NSBezierPath,
        color: NSColor,
        alpha: CGFloat,
        scale: CGFloat
    ) {
        NSGraphicsContext.saveGraphicsState()
        clipPath.addClip()

        let lines = NSBezierPath()
        let spacing = 13 * scale
        var x = rect.minX - rect.height
        while x < rect.maxX {
            lines.move(to: NSPoint(x: x, y: rect.minY))
            lines.line(to: NSPoint(x: x + rect.height, y: rect.maxY))
            x += spacing
        }
        lines.lineWidth = 2 * scale
        color.withAlphaComponent(alpha).setStroke()
        lines.stroke()

        NSGraphicsContext.restoreGraphicsState()
    }

    private static func point(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> NSPoint {
        NSPoint(
            x: rect.minX + x / 18 * rect.width,
            y: rect.minY + y / 18 * rect.height
        )
    }
}
