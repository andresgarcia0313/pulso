import AppKit
import Nucleo
import Observation
import Sensores
import SwiftUI

@MainActor @Observable final class ModeloPanel {
    var medidas: [Medida] = []
    var consumidores: [Consumidor] = []

    /// Se repite mientras el panel está abierto; SwiftUI la cancela al cerrarlo.
    func seguirConsumidores() async {
        while !Task.isCancelled {
            consumidores = await Task.detached(priority: .utility) { Consumidores.leer() }.value
            try? await Task.sleep(for: .seconds(3))
        }
    }
}

struct PanelVivo: View {
    let modelo: ModeloPanel

    var body: some View {
        Panel(medidas: modelo.medidas, consumidores: modelo.consumidores,
              abrirMonitor: {
                  NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Utilities/Activity Monitor.app"))
              },
              salir: { NSApp.terminate(nil) })
            .task { await modelo.seguirConsumidores() }
    }
}
