import AppKit
import Nucleo
import Sensores

let argumentos = CommandLine.arguments
if argumentos.contains("--mcp") {
    HerramientasMcp.servidor().atender()
} else if argumentos.contains("--medir") {
    let muestreador = Muestreador()
    Thread.sleep(forTimeInterval: 1)
    for m in Reglas.medidas(muestreador.leer()) { print(m.indicador.nombre, m.corto, m.completo, m.estado, separator: " | ") }
} else if argumentos.contains("--costo") {
    Costo.medir()
} else if let i = argumentos.firstIndex(of: "--vista-previa"), argumentos.indices.contains(i + 1) {
    _ = NSApplication.shared
    try VistaPrevia.guardar(en: URL(fileURLWithPath: argumentos[i + 1]))
} else {
    let otras = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "-")
    if otras.contains(where: { $0.processIdentifier != getpid() }) { exit(0) }
    let app = NSApplication.shared
    let aplicacion = Aplicacion(soloUno: argumentos.contains("--colocar"))
    app.setActivationPolicy(.accessory)
    app.delegate = aplicacion
    app.run()
}
