import AppKit

let size: CGFloat = 1024
let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
    let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
    NSGraphicsContext.current?.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
    shadow.shadowOffset = NSSize(width: 0, height: -12)
    shadow.shadowBlurRadius = 24
    shadow.set()
    let bg = NSBezierPath(roundedRect: tile, xRadius: 185, yRadius: 185)
    NSColor(red: 0.20, green: 0.55, blue: 0.85, alpha: 1).setFill()
    bg.fill()
    NSGraphicsContext.current?.restoreGraphicsState()
    NSGradient(starting: NSColor(red: 0.35, green: 0.75, blue: 0.95, alpha: 1), ending: NSColor(red: 0.13, green: 0.40, blue: 0.75, alpha: 1))?.draw(in: bg, angle: -90)

    let paper = NSBezierPath(roundedRect: NSRect(x: 560, y: 200, width: 250, height: 310), xRadius: 24, yRadius: 24)
    NSColor.white.setFill()
    paper.fill()
    NSColor(white: 0.75, alpha: 1).setFill()
    for i in 0..<4 { NSBezierPath(roundedRect: NSRect(x: 600, y: 430 - CGFloat(i) * 55, width: i == 3 ? 110 : 170, height: 18), xRadius: 9, yRadius: 9).fill() }

    let grey = NSColor(red: 0.62, green: 0.65, blue: 0.70, alpha: 1)
    let darkGrey = NSColor(red: 0.50, green: 0.53, blue: 0.58, alpha: 1)
    darkGrey.setFill()
    NSBezierPath(ovalIn: NSRect(x: 170, y: 430, width: 270, height: 330)).fill()
    NSBezierPath(ovalIn: NSRect(x: 520, y: 430, width: 270, height: 330)).fill()
    grey.setFill()
    NSBezierPath(ovalIn: NSRect(x: 300, y: 420, width: 360, height: 360)).fill()

    let trunk = NSBezierPath()
    trunk.move(to: NSPoint(x: 480, y: 500))
    trunk.curve(to: NSPoint(x: 470, y: 280), controlPoint1: NSPoint(x: 480, y: 400), controlPoint2: NSPoint(x: 450, y: 340))
    trunk.curve(to: NSPoint(x: 600, y: 300), controlPoint1: NSPoint(x: 500, y: 210), controlPoint2: NSPoint(x: 590, y: 230))
    trunk.lineWidth = 90
    trunk.lineCapStyle = .round
    grey.setStroke()
    trunk.stroke()

    NSColor(white: 0.12, alpha: 1).setFill()
    NSBezierPath(ovalIn: NSRect(x: 395, y: 600, width: 42, height: 52)).fill()
    NSBezierPath(ovalIn: NSRect(x: 523, y: 600, width: 42, height: 52)).fill()
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: 410, y: 628, width: 14, height: 14)).fill()
    NSBezierPath(ovalIn: NSRect(x: 538, y: 628, width: 14, height: 14)).fill()
    return true
}

let out = URL(fileURLWithPath: CommandLine.arguments[1])
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: out)
