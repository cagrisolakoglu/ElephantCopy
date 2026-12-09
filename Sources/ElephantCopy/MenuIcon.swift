import AppKit

enum MenuIcon {
    static func elephant(size: CGFloat = 18) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.scaleBy(x: size / 18, y: size / 18)
            NSColor.black.setFill()
            NSBezierPath(ovalIn: NSRect(x: 0.5, y: 6, width: 6.5, height: 9)).fill()
            NSBezierPath(ovalIn: NSRect(x: 11, y: 6, width: 6.5, height: 9)).fill()
            let head = NSBezierPath(ovalIn: NSRect(x: 4, y: 6, width: 10, height: 10))
            ctx.setBlendMode(.clear)
            head.lineWidth = 2
            head.stroke()
            ctx.setBlendMode(.normal)
            head.fill()
            let trunk = NSBezierPath()
            trunk.move(to: NSPoint(x: 9, y: 8))
            trunk.curve(to: NSPoint(x: 9, y: 2.2), controlPoint1: NSPoint(x: 9, y: 5), controlPoint2: NSPoint(x: 8.2, y: 3))
            trunk.curve(to: NSPoint(x: 12, y: 3), controlPoint1: NSPoint(x: 10, y: 1.2), controlPoint2: NSPoint(x: 11.5, y: 1.6))
            trunk.lineWidth = 2.6
            trunk.lineCapStyle = .round
            NSColor.black.setStroke()
            trunk.stroke()
            ctx.setBlendMode(.clear)
            NSBezierPath(ovalIn: NSRect(x: 6.4, y: 10.6, width: 1.6, height: 1.9)).fill()
            NSBezierPath(ovalIn: NSRect(x: 10, y: 10.6, width: 1.6, height: 1.9)).fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
