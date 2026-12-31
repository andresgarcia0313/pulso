import AppKit
import Nucleo
import os

/// Decide el tamaño del dibujo según si macOS dejó el icono a la vista o lo ocultó por falta de espacio.
@MainActor final class Vigia {
    private static let registro = Logger(subsystem: "co.andres.pulso", category: "espacio")
    private static let caduca: TimeInterval = 600
    private var espacio = Espacio()
    private var esperar = 0
    private var anotado = ""
    private var aprendido = Date()

    var tamano: Tamano { espacio.tamano }

    func alFrente(_ programa: String) {
        if Date().timeIntervalSince(aprendido) > Self.caduca { olvidar() }
        espacio.alFrente(programa)
        esperar = 2 // macOS reacomoda la barra después de cambiar de programa
    }

    func olvidar() {
        espacio.olvidar()
        aprendido = Date()
    }

    /// Se llama en cada medición, antes de dibujar.
    func revisar(_ ventana: NSWindow?) {
        guard let ventana else { return }
        let visible = ventana.occlusionState.contains(.visible)
        let nota = "\(NSWorkspace.shared.frontmostApplication?.localizedName ?? "-") \(visible) \(ventana.frame) \(espacio.tamano)"
        if nota != anotado {
            anotado = nota
            Self.registro.notice("\(nota, privacy: .public)")
        }
        if esperar > 0 { return esperar -= 1 }
        if !visible, espacio.noCupo() { esperar = 1 }
    }
}
