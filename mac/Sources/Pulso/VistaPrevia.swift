import AppKit
import Nucleo
import Sensores
import SwiftUI

/// Guarda en PNG lo mismo que se verá en pantalla, con el código real de dibujo.
@MainActor enum VistaPrevia {
    static func guardar(en carpeta: URL) throws {
        let m = Muestreador()
        Thread.sleep(forTimeInterval: 1)
        let casos: [(String, Lectura)] = [("ahora", m.leer()), ("tranquilo", ejemplo(.tranquilo)), ("saturado", ejemplo(.saturado))]
        let programas = Consumidores.leer()
        for (nombre, lectura) in casos {
            let medidas = Reglas.medidas(lectura)
            for (tema, apariencia) in [("oscuro", NSAppearance.Name.darkAqua), ("claro", .aqua)] {
                let a = NSAppearance(named: apariencia)!
                let barra = DibujoBarra.imagen(medidas)
                for escala in [2, 6] { // 2 es el tamaño real de la pantalla; 6, para revisar el detalle
                    try png(barra.size, escala, a) { barra.draw(in: NSRect(origin: .zero, size: barra.size)) }
                        .write(to: carpeta.appending(path: "barra-\(nombre)-\(tema)-\(escala)x.png"))
                }
                let lista = nombre == "ahora" ? programas : ejemploProgramas(nombre)
                let vista = NSHostingView(rootView: Panel(medidas: medidas, consumidores: lista)
                    .background(Color(nsColor: .windowBackgroundColor)))
                vista.appearance = a
                vista.frame.size = vista.fittingSize
                let ventana = NSWindow(contentRect: vista.frame, styleMask: .borderless, backing: .buffered, defer: false)
                ventana.appearance = a
                ventana.contentView = vista
                vista.layoutSubtreeIfNeeded()
                let mapa = vista.bitmapImageRepForCachingDisplay(in: vista.bounds)!
                a.performAsCurrentDrawingAppearance { vista.cacheDisplay(in: vista.bounds, to: mapa) }
                try mapa.representation(using: .png, properties: [:])!
                    .write(to: carpeta.appending(path: "panel-\(nombre)-\(tema).png"))
            }
        }
    }

    private enum Caso { case tranquilo, saturado }

    private static func ejemplo(_ caso: Caso) -> Lectura {
        let mal = caso == .saturado
        return Lectura(temperatura: mal ? 96 : 48, carga: mal ? 99 : 3, nucleos: 10, procesador: mal ? 0.99 : 0.18,
                       memoriaUsada: mal ? 23.4 : 14.6, memoriaTotal: 24, presion: mal ? .critica : .normal,
                       virtualUsada: mal ? 14.2 : 1.4, discoUsado: mal ? 890 : 655, discoTotal: 994)
    }

    /// Las imágenes de muestra no enseñan los programas de quien las genera.
    private static func ejemploProgramas(_ caso: String) -> [Consumidor] {
        let partes = caso == "saturado" ? [0.62, 0.21, 0.09, 0.04] : [0.08, 0.05, 0.03, 0.01]
        return zip(["Compilador", "Navegador", "Videollamada", "Música"], partes).enumerated()
            .map { Consumidor(id: $0.offset, nombre: $0.element.0, parte: $0.element.1) }
    }

    private static func png(_ tamano: NSSize, _ escala: Int, _ apariencia: NSAppearance, _ dibujar: @escaping () -> Void) -> Data {
        let mapa = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(tamano.width) * escala,
                                    pixelsHigh: Int(tamano.height) * escala, bitsPerSample: 8, samplesPerPixel: 4,
                                    hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        mapa.size = tamano
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: mapa)
        apariencia.performAsCurrentDrawingAppearance(dibujar)
        NSGraphicsContext.restoreGraphicsState()
        return mapa.representation(using: .png, properties: [:])!
    }
}
