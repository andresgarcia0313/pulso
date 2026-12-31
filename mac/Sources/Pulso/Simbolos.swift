import AppKit
import Nucleo

/// Guarda cada icono ya coloreado: crearlo en cada dibujo era lo más caro.
@MainActor final class Simbolos {
    private var guardados: [String: NSImage] = [:]

    func pedir(_ indicador: Indicador, _ tinta: NSColor) -> NSImage? {
        // El color depende de la apariencia de la barra, que cambia con el fondo de pantalla.
        guard let fija = NSColor(cgColor: tinta.cgColor) else { return nil }
        let clave = "\(indicador.rawValue) \(fija.description)"
        if let listo = guardados[clave] { return listo }
        let ajuste = NSImage.SymbolConfiguration(pointSize: 7.5, weight: .heavy).applying(.init(paletteColors: [fija]))
        let nuevo = NSImage(systemSymbolName: indicador.simboloBarra, accessibilityDescription: nil)?
            .withSymbolConfiguration(ajuste)
        guardados[clave] = nuevo
        return nuevo
    }
}
