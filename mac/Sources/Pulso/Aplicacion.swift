import AppKit
import Nucleo
import SwiftUI

@MainActor final class Aplicacion: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let soloUno: Bool
    private let modelo = ModeloPanel()
    private let ventana = NSPopover()
    private let vigia = Vigia()
    private var icono: NSStatusItem?
    private var motor: Motor?
    private var dibujado: [String] = []

    /// `soloUno` muestra un medidor: angosto, macOS permite arrastrarlo a su puesto la primera vez.
    init(soloUno: Bool) { self.soloUno = soloUno }

    func applicationDidFinishLaunching(_: Notification) {
        let nuevo = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        nuevo.autosaveName = "Pulso"
        nuevo.button?.target = self
        nuevo.button?.action = #selector(alternar)
        icono = nuevo
        ventana.behavior = .transient
        ventana.delegate = self
        let motor = Motor { [weak self] in self?.recibir($0) }
        self.motor = motor
        motor.arrancar()
        let avisos = NSWorkspace.shared.notificationCenter
        avisos.addObserver(self, selector: #selector(pantallaApagada), name: NSWorkspace.screensDidSleepNotification, object: nil)
        avisos.addObserver(self, selector: #selector(reanudar), name: NSWorkspace.screensDidWakeNotification, object: nil)
        avisos.addObserver(self, selector: #selector(otroPrograma), name: NSWorkspace.didActivateApplicationNotification, object: nil)
        avisos.addObserver(self, selector: #selector(otroEscritorio), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(energiaCambio), name: .NSProcessInfoPowerStateDidChange, object: nil)
    }

    private func recibir(_ todas: [Medida]) {
        ultimas = todas
        if ventana.isShown { modelo.medidas = todas }
        if !soloUno { vigia.revisar(icono?.button?.window) }
        let medidas = soloUno ? Array(todas.prefix(1)) : vigia.tamano.elegir(todas)
        // Solo se redibuja si cambia algo que se alcance a ver.
        let visible = medidas.map { "\($0.indicador) \($0.corto) \($0.estado) \(Int($0.fraccion * 50))" }
        guard visible != dibujado, let boton = icono?.button else { return }
        dibujado = visible
        boton.image = DibujoBarra.imagen(medidas)
        let v = Veredicto(todas)
        boton.setAccessibilityLabel("Pulso: \(v.titulo). " + todas.map { "\($0.indicador.nombre) \($0.completo)" }.joined(separator: ", "))
    }

    private var ultimas: [Medida] = []

    @objc private func alternar() {
        guard let boton = icono?.button else { return }
        if ventana.isShown { return ventana.performClose(nil) }
        modelo.medidas = ultimas
        let contenido = NSHostingController(rootView: PanelVivo(modelo: modelo))
        contenido.sizingOptions = .preferredContentSize
        ventana.contentViewController = contenido
        ventana.show(relativeTo: boton.bounds, of: boton, preferredEdge: .minY)
        ventana.contentViewController?.view.window?.makeKey()
    }

    func popoverDidClose(_: Notification) { ventana.contentViewController = nil } // libera el panel
    @objc private func pantallaApagada() { motor?.pausar() }
    @objc private func otroPrograma(_ aviso: Notification) {
        let programa = aviso.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        vigia.alFrente(programa?.bundleIdentifier ?? "-")
        if !ultimas.isEmpty { recibir(ultimas) }
    }

    @objc private func otroEscritorio() { vigia.olvidar() }
    @objc private func reanudar() { motor?.arrancar() }
    // Este aviso puede llegar en otro hilo.
    @objc private nonisolated func energiaCambio() { DispatchQueue.main.async { [weak self] in self?.motor?.ajustarRitmo() } }
}
