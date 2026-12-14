import AppKit

/// Stato complessivo mostrato dall'icona nella barra di stato.
enum StatusIconState: CaseIterable {
    /// Nessun tunnel attivo.
    case idle
    /// Almeno un tunnel in connessione o in riconnessione.
    case connecting
    /// Tutti i tunnel richiesti sono connessi.
    case connected
    /// Almeno un tunnel è in errore.
    case error
}

/// Icona a colori (non "template") per la barra di stato: un piccolo portale di galleria
/// in rilievo, con anello colorato secondo lo stato e una luce in fondo.
enum StatusIcon {
    /// Dimensione in punti dell'icona nella barra di stato.
    static let size = NSSize(width: 20, height: 18)

    private static var cache: [StatusIconState: NSImage] = [:]

    static func image(for state: StatusIconState) -> NSImage {
        if let cached = cache[state] { return cached }
        let image = NSImage(size: size, flipped: false) { rect in
            draw(state: state, in: rect)
            return true
        }
        image.isTemplate = false
        image.accessibilityDescription = "ShuttleBar"
        cache[state] = image
        return image
    }

    /// Colori dell'anello: (chiaro in alto, scuro in basso).
    private static func ringColors(_ state: StatusIconState) -> (NSColor, NSColor) {
        switch state {
        case .idle:       return (rgb(196, 202, 214), rgb(112, 120, 138))
        case .connecting: return (rgb(255, 214, 102), rgb(235, 128, 30))
        case .connected:  return (rgb(120, 230, 140), rgb(24, 150, 72))
        case .error:      return (rgb(255, 130, 120), rgb(200, 36, 44))
        }
    }

    static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
        NSColor(srgbRed: r / 255, green: g / 255, blue: b / 255, alpha: a)
    }

    /// Disegna l'icona in un rettangolo qualsiasi (usato anche per le anteprime ingrandite).
    static func draw(state: StatusIconState, in rect: NSRect) {
        let s = min(rect.width / size.width, rect.height / size.height)
        let ox = rect.midX - size.width * s / 2
        let oy = rect.midY - size.height * s / 2
        func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: ox + x * s, y: oy + y * s) }

        // Forma ad arco del portale: base piatta, sommità semicircolare.
        func arch(left: CGFloat, right: CGFloat, bottom: CGFloat, top: CGFloat) -> NSBezierPath {
            let r = (right - left) / 2
            let path = NSBezierPath()
            path.move(to: p(left, bottom))
            path.line(to: p(left, top - r))
            path.appendArc(withCenter: p(left + r, top - r), radius: r * s, startAngle: 180, endAngle: 0, clockwise: true)
            path.line(to: p(right, bottom))
            path.close()
            return path
        }

        let (light, dark) = ringColors(state)

        // Ombra leggera sotto il portale, per il rilievo.
        let shadow = NSShadow()
        shadow.shadowColor = NSColor(white: 0, alpha: 0.35)
        shadow.shadowBlurRadius = 1.2 * s
        shadow.shadowOffset = NSSize(width: 0, height: -0.6 * s)

        // Anello esterno con sfumatura verticale.
        let outer = arch(left: 1.5, right: 18.5, bottom: 1.2, top: 17.2)
        NSGraphicsContext.saveGraphicsState()
        shadow.set()
        dark.setFill()
        outer.fill()
        NSGraphicsContext.restoreGraphicsState()
        NSGradient(starting: light, ending: dark)!.draw(in: outer, angle: -90)

        // Riflesso lucido sulla parte alta dell'anello.
        NSGraphicsContext.saveGraphicsState()
        outer.addClip()
        let gloss = NSBezierPath(ovalIn: NSRect(x: ox + 0 * s, y: oy + 9.5 * s, width: 20 * s, height: 12 * s))
        NSGradient(starting: NSColor(white: 1, alpha: 0.55), ending: NSColor(white: 1, alpha: 0))!.draw(in: gloss, angle: -90)
        NSGraphicsContext.restoreGraphicsState()

        // Bordo sottile per staccare l'icona sia su barra chiara sia scura.
        dark.blended(withFraction: 0.35, of: .black)!.setStroke()
        outer.lineWidth = max(0.5, 0.6 * s)
        outer.stroke()

        // Apertura della galleria (scura, sfumata).
        let inner = arch(left: 5.2, right: 14.8, bottom: 1.2, top: 13.4)
        NSGradient(starting: rgb(40, 52, 96), ending: rgb(8, 12, 30))!.draw(in: inner, angle: -90)

        // Luce in fondo alla galleria: accesa quando c'è almeno un tunnel attivo.
        let glowCenter = p(10, 5.6)
        let glowColor: NSColor
        switch state {
        case .idle: glowColor = rgb(150, 158, 178, 0.55)
        case .connecting: glowColor = rgb(255, 226, 120)
        case .connected: glowColor = rgb(255, 246, 170)
        case .error: glowColor = rgb(255, 170, 160)
        }
        NSGraphicsContext.saveGraphicsState()
        inner.addClip()
        let radial = NSGradient(colors: [glowColor, glowColor.withAlphaComponent(0)])!
        radial.draw(fromCenter: glowCenter, radius: 0, toCenter: glowCenter, radius: 4.2 * s, options: [])
        let dot = NSBezierPath(ovalIn: NSRect(x: glowCenter.x - 1.3 * s, y: glowCenter.y - 1.3 * s, width: 2.6 * s, height: 2.6 * s))
        (state == .idle ? rgb(170, 176, 192) : NSColor.white).setFill()
        dot.fill()
        NSGraphicsContext.restoreGraphicsState()
    }
}
