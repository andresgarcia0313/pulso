import Testing
@testable import Sensores

@Suite struct ConsumidoresTests {
    let muestra = " 10  50.0 rsync\n 11 100.0 Google Chrome He\n 12  70.0 (rsync)\nbasura\n 13 x malo\n"

    @Test func sumaLosProcesosDelMismoNombre() {
        let r = Consumidores.interpretar(muestra, maximo: 4, nucleos: 10)
        #expect(r.map(\.nombre) == ["rsync", "Google Chrome He"])
        #expect(abs(r[0].parte - 0.12) < 0.0001 && r[0].id == 10)
    }

    @Test func respetaElMaximoYElTextoVacio() {
        #expect(Consumidores.interpretar(muestra, maximo: 1, nucleos: 10).count == 1)
        #expect(Consumidores.interpretar("", maximo: 4, nucleos: 0).isEmpty)
    }
}

@Test func lecturaRealTieneValoresPosibles() {
    let l = Muestreador().leer()
    #expect(l.nucleos > 0 && l.memoriaTotal > 1 && l.memoriaUsada > 0 && l.memoriaUsada <= l.memoriaTotal)
    #expect(l.discoTotal > l.discoUsado && l.discoUsado > 0 && (0...1).contains(l.procesador))
}
