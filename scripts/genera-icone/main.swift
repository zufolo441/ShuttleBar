// Genera l'icona dell'app (tutte le dimensioni dell'AppIcon) e le anteprime dell'icona
// della barra di stato.
//
// Uso (dalla cartella del progetto):
//   swiftc -o /tmp/genera-icone scripts/genera-icone/main.swift ShuttleBar/Icons/StatusIcon.swift
//   /tmp/genera-icone [cartella-anteprime]
//
import AppKit

func bitmap(_ size: Int, _ draw: () -> Void) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

func save(_ rep: NSBitmapImageRep, _ path: String) {
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

let c = StatusIcon.rgb

// MARK: - Icona dell'app (1024 × 1024)

func drawAppIcon() {
    let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
    let shape = NSBezierPath(roundedRect: tile, xRadius: 186, yRadius: 186)

    // Cielo notturno: indaco in alto, verde acqua in basso.
    NSGraphicsContext.saveGraphicsState()
    shape.addClip()
    NSGradient(colors: [c(58, 44, 150, 1), c(34, 92, 170, 1), c(18, 165, 160, 1)])!.draw(in: tile, angle: -90)

    // Nodi di rete collegati, nel cielo.
    let nodes = [NSPoint(x: 250, y: 790), NSPoint(x: 380, y: 840), NSPoint(x: 520, y: 800),
                 NSPoint(x: 660, y: 850), NSPoint(x: 780, y: 770)]
    let links = NSBezierPath()
    links.move(to: nodes[0])
    for n in nodes.dropFirst() { links.line(to: n) }
    links.lineWidth = 6
    NSColor(white: 1, alpha: 0.35).setStroke()
    links.stroke()
    for (i, n) in nodes.enumerated() {
        let r: CGFloat = i == 2 ? 20 : 14
        NSColor(white: 1, alpha: 0.9).setFill()
        NSBezierPath(ovalIn: NSRect(x: n.x - r, y: n.y - r, width: 2 * r, height: 2 * r)).fill()
    }

    // Collina su cui si apre la galleria.
    let hill = NSBezierPath()
    hill.move(to: NSPoint(x: 100, y: 100))
    hill.line(to: NSPoint(x: 100, y: 520))
    hill.curve(to: NSPoint(x: 924, y: 540), controlPoint1: NSPoint(x: 360, y: 760), controlPoint2: NSPoint(x: 700, y: 760))
    hill.line(to: NSPoint(x: 924, y: 100))
    hill.close()
    NSGradient(starting: c(46, 70, 120, 1), ending: c(20, 34, 70, 1))!.draw(in: hill, angle: -90)
    NSGraphicsContext.restoreGraphicsState()

    // Portale della galleria: anello arancio in rilievo.
    func arch(_ l: CGFloat, _ r: CGFloat, _ b: CGFloat, _ t: CGFloat) -> NSBezierPath {
        let rad = (r - l) / 2
        let p = NSBezierPath()
        p.move(to: NSPoint(x: l, y: b))
        p.line(to: NSPoint(x: l, y: t - rad))
        p.appendArc(withCenter: NSPoint(x: l + rad, y: t - rad), radius: rad, startAngle: 180, endAngle: 0, clockwise: true)
        p.line(to: NSPoint(x: r, y: b))
        p.close()
        return p
    }
    NSGraphicsContext.saveGraphicsState()
    shape.addClip()
    let ring = arch(262, 762, 100, 640)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(white: 0, alpha: 0.45)
    shadow.shadowBlurRadius = 28
    shadow.shadowOffset = NSSize(width: 0, height: -10)
    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    c(220, 110, 30, 1).setFill()
    ring.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(starting: c(255, 200, 90, 1), ending: c(225, 100, 30, 1))!.draw(in: ring, angle: -90)

    // Conci della volta (linee radiali leggere).
    let center = NSPoint(x: 512, y: 390)
    NSColor(white: 0, alpha: 0.12).setStroke()
    for i in 1..<9 {
        let a = CGFloat(i) * .pi / 9
        let seg = NSBezierPath()
        seg.move(to: NSPoint(x: center.x + cos(a) * 190, y: center.y + sin(a) * 190))
        seg.line(to: NSPoint(x: center.x + cos(a) * 250, y: center.y + sin(a) * 250))
        seg.lineWidth = 6
        seg.stroke()
    }

    // Riflesso lucido.
    NSGraphicsContext.saveGraphicsState()
    ring.addClip()
    NSGradient(starting: NSColor(white: 1, alpha: 0.45), ending: NSColor(white: 1, alpha: 0))!
        .draw(in: NSBezierPath(ovalIn: NSRect(x: 230, y: 470, width: 560, height: 260)), angle: -90)
    NSGraphicsContext.restoreGraphicsState()

    // Apertura con luce in fondo.
    let opening = arch(322, 702, 100, 580)
    NSGradient(starting: c(30, 40, 86, 1), ending: c(6, 10, 26, 1))!.draw(in: opening, angle: -90)
    NSGraphicsContext.saveGraphicsState()
    opening.addClip()
    let lightCenter = NSPoint(x: 512, y: 300)
    NSGradient(colors: [c(255, 248, 190, 1), c(255, 220, 120, 0.6), c(255, 200, 90, 0)])!
        .draw(fromCenter: lightCenter, radius: 0, toCenter: lightCenter, radius: 210, options: [])

    // Navetta che esce dalla galleria.
    let body = NSBezierPath(roundedRect: NSRect(x: 382, y: 150, width: 260, height: 120), xRadius: 60, yRadius: 60)
    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    NSColor.white.setFill()
    body.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(starting: .white, ending: c(205, 225, 240, 1))!.draw(in: body, angle: -90)
    let window = NSBezierPath(roundedRect: NSRect(x: 420, y: 205, width: 184, height: 42), xRadius: 21, yRadius: 21)
    NSGradient(starting: c(90, 220, 255, 1), ending: c(20, 130, 220, 1))!.draw(in: window, angle: -90)
    c(255, 120, 60, 1).setFill()
    NSBezierPath(roundedRect: NSRect(x: 382, y: 172, width: 260, height: 14), xRadius: 7, yRadius: 7).fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.restoreGraphicsState()
}

let master = bitmap(1024, drawAppIcon)
let set = "ShuttleBar/Assets.xcassets/AppIcon.appiconset"
let masterPath = NSTemporaryDirectory() + "ShuttleBar-icon-1024.png"
save(master, masterPath)
for size in [16, 32, 128, 256, 512] {
    for (scale, suffix) in [(1, ""), (2, "@2x")] {
        let px = size * scale
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/sips")
        p.arguments = ["-z", "\(px)", "\(px)", masterPath, "--out", "\(set)/icon_\(size)\(suffix).png"]
        p.standardOutput = FileHandle.nullDevice
        try! p.run(); p.waitUntilExit()
    }
}
print("Icona dell'app aggiornata in \(set)")

// MARK: - Anteprime (facoltative)

if CommandLine.arguments.count > 1 {
    let out = CommandLine.arguments[1]
    save(master, out + "/app-icon-1024.png")

    // Barra di stato: i quattro stati su barra chiara e scura, a dimensione reale @2x e ingranditi.
    let states = StatusIconState.allCases
    let w = 760, h = 300
    let strip = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                                 samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                                 bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: strip)
    c(246, 246, 248, 1).setFill(); NSRect(x: 0, y: 150, width: w, height: 150).fill()
    c(30, 30, 34, 1).setFill(); NSRect(x: 0, y: 0, width: w, height: 150).fill()
    for (row, y) in [(0, 150), (1, 0)] {
        _ = row
        for (i, st) in states.enumerated() {
            // ingrandito ×5
            StatusIcon.draw(state: st, in: NSRect(x: 30 + i * 180, y: y + 30, width: 100, height: 90))
            // dimensione reale @2x (40×36 px)
            StatusIcon.draw(state: st, in: NSRect(x: 140 + i * 180, y: y + 57, width: 40, height: 36))
        }
    }
    NSGraphicsContext.restoreGraphicsState()
    save(strip, out + "/status-icons.png")
    print("Anteprime in \(out)")
}
