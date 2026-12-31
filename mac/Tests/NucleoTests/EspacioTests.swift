import Testing
@testable import Nucleo

@Suite struct EspacioTests {
    @Test func seEncogePasoAPasoYSeDetieneEnElMinimo() {
        var e = Espacio()
        e.alFrente("chrome")
        #expect(e.tamano == .completo)
        #expect(e.noCupo() && e.tamano == .medio)
        #expect(e.noCupo() && e.tamano == .minimo)
        #expect(!e.noCupo() && e.tamano == .minimo)
    }

    @Test func recuerdaPorProgramaHastaQueOlvida() {
        var e = Espacio()
        e.alFrente("chrome")
        _ = e.noCupo()
        e.alFrente("konsole")
        #expect(e.tamano == .completo)
        e.alFrente("chrome")
        #expect(e.tamano == .medio)
        e.olvidar()
        e.alFrente("chrome")
        #expect(e.tamano == .completo)
    }

    @Test func elMinimoMuestraLoQuePeorEsta() {
        #expect(Tamano.minimo.elegir(Reglas.medidas(lectura())).map(\.indicador) == [.carga])
        #expect(Tamano.minimo.elegir(Reglas.medidas(lectura(presion: .critica))).map(\.indicador) == [.memoria])
        #expect(Tamano.minimo.elegir([]).isEmpty)
        #expect(Tamano.medio.elegir(Reglas.medidas(lectura())).count == 3)
    }
}
