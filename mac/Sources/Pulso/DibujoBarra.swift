import AppKit
import Nucleo

/// Dibuja los medidores de la barra de menús. No guarda estado: mismas medidas, misma imagen.
@MainActor enum DibujoBarra {
    private static let simbolos = Simbolos()
    static let diametro = 22.0
    static let trazo = 2.0
    static let separacion = 2.5
    /// Hueco de 90° en la base, donde va el icono que dice qué se mide.
    static let recorrido = 270.0
    static let anchoDisco = 10.0
    private static let fuente: NSFont = {
        let base = NSFont.monospacedDigitSystemFont(ofSize: 10, weight: .semibold)
        return base.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: 10) } ?? base
    }()

    static func imagen(_ medidas: [Medida]) -> NSImage {
        let anchos = medidas.map { $0.indicador == .disco ? anchoDisco : diametro }
        let ancho = anchos.reduce(0, +) + separacion * Double(max(medidas.count - 1, 0))
        let imagen = NSImage(size: NSSize(width: ancho, height: diametro), flipped: false) { _ in
            MainActor.assumeIsolated { pintar(medidas, anchos) } // AppKit dibuja la barra en el hilo principal
            return true
        }
        imagen.isTemplate = false
        return imagen
    }

    private static func pintar(_ medidas: [Medida], _ anchos: [Double]) {
        var x = 0.0
        for (medida, ancho) in zip(medidas, anchos) {
            let marco = NSRect(x: x, y: 0, width: ancho, height: diametro)
            medida.indicador == .disco ? barra(medida, marco) : anillo(medida, marco)
            x += ancho + separacion
        }
    }

    private static func anillo(_ m: Medida, _ marco: NSRect) {
        let critico = m.estado == .critico
        if critico {
            NSColor.discoCritico.setFill()
            NSBezierPath(ovalIn: marco).fill()
        } else {
            arco(marco, hasta: 1, NSColor.labelColor.withAlphaComponent(0.25))
            arco(marco, hasta: m.fraccion, m.estado.tinta)
        }
        let tinta: NSColor = critico ? .white : .labelColor
        let texto = NSAttributedString(string: m.corto, attributes: [.font: fuente, .foregroundColor: tinta])
        let t = texto.size()
        texto.draw(at: NSPoint(x: marco.midX - t.width / 2, y: marco.midY - t.height / 2 + 2.5))
        icono(m.indicador, NSPoint(x: marco.midX, y: marco.minY + 4.5), critico ? .white : m.indicador.tintaIcono)
    }

    /// Va de abajo a la izquierda hasta abajo a la derecha, como un velocímetro.
    private static func arco(_ marco: NSRect, hasta fraccion: Double, _ color: NSColor) {
        guard fraccion > 0 else { return }
        let trazado = NSBezierPath()
        trazado.appendArc(withCenter: NSPoint(x: marco.midX, y: marco.midY), radius: (diametro - trazo) / 2,
                          startAngle: 225, endAngle: 225 - recorrido * fraccion, clockwise: true)
        trazado.lineWidth = trazo
        trazado.lineCapStyle = .round
        color.setStroke()
        trazado.stroke()
    }

    private static func icono(_ i: Indicador, _ centro: NSPoint, _ tinta: NSColor) {
        guard let dibujo = simbolos.pedir(i, tinta) else { return }
        let t = dibujo.size
        dibujo.draw(in: NSRect(x: centro.x - t.width / 2, y: centro.y - t.height / 2, width: t.width, height: t.height))
    }

    private static func barra(_ m: Medida, _ marco: NSRect) {
        let caja = NSRect(x: marco.midX - 3, y: marco.minY + 9.5, width: 6, height: marco.height - 9.5)
        let forma = NSBezierPath(roundedRect: caja, xRadius: 2.5, yRadius: 2.5)
        NSColor.labelColor.withAlphaComponent(0.25).setFill()
        forma.fill()
        NSGraphicsContext.saveGraphicsState()
        forma.addClip()
        m.estado.tinta.setFill()
        NSRect(x: caja.minX, y: caja.minY, width: caja.width, height: caja.height * m.fraccion).fill()
        NSGraphicsContext.restoreGraphicsState()
        icono(.disco, NSPoint(x: marco.midX, y: marco.minY + 4.5), Indicador.disco.tintaIcono)
    }
}
