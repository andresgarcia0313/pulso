import Testing
@testable import Nucleo

func lectura(temperatura: Double? = 55, carga: Double = 3, procesador: Double = 0.2,
             usada: Double = 12, presion: Lectura.Presion = .normal,
             virtual: Double = 1, disco: Double = 600) -> Lectura {
    Lectura(temperatura: temperatura, carga: carga, nucleos: 10, procesador: procesador,
            memoriaUsada: usada, memoriaTotal: 24, presion: presion,
            virtualUsada: virtual, discoUsado: disco, discoTotal: 1000)
}

private func una(_ i: Indicador, _ l: Lectura) -> Medida { Reglas.medidas(l).first { $0.indicador == i }! }

@Suite struct ReglasTests {
    @Test func siempreSeisEnElMismoOrden() {
        #expect(Reglas.medidas(lectura()).map(\.indicador) == Indicador.allCases)
    }

    @Test(arguments: [(11.9, Estado.normal), (12, .exigido), (19.9, .exigido), (20, .critico)])
    func cargaCambiaEnSusUmbrales(carga: Double, esperado: Estado) {
        #expect(una(.carga, lectura(carga: carga)).estado == esperado)
    }

    @Test func memoriaSigueElAvisoDeMacOSYNoElPorcentaje() {
        #expect(una(.memoria, lectura(usada: 23)).estado == .normal)
        #expect(una(.memoria, lectura(usada: 8, presion: .critica)).estado == .critico)
    }

    @Test func enLaBarraNuncaHayMasDeDosCifras() {
        let extremo = lectura(temperatura: 99, carga: 250, procesador: 1, usada: 40, virtual: 300, disco: 1000)
        #expect(Reglas.medidas(extremo).allSatisfy { $0.corto.count <= 2 })
        #expect(una(.carga, extremo).completo == "250, ideal hasta 10")
    }

    @Test func laFraccionNoSeSaleDeCeroAUno() {
        for l in [lectura(temperatura: -5, carga: -1), lectura(temperatura: 120, carga: 999, procesador: 3)] {
            #expect(Reglas.medidas(l).allSatisfy { (0...1).contains($0.fraccion) })
        }
    }

    @Test func sinSensorDeTemperaturaLoDice() {
        let m = una(.temperatura, lectura(temperatura: nil))
        #expect(m.completo == "Sin dato" && m.estado == .normal)
    }

    @Test func totalesEnCeroNoRompen() {
        let l = Lectura(temperatura: 50, carga: 1, nucleos: 0, procesador: .nan, memoriaUsada: 1, memoriaTotal: 0,
                        presion: .normal, virtualUsada: 0, discoUsado: 0, discoTotal: 0)
        #expect(Reglas.medidas(l).allSatisfy { $0.fraccion == 0 || $0.indicador == .temperatura })
    }
}

@Suite struct VeredictoTests {
    @Test func tranquilo() { #expect(Veredicto(Reglas.medidas(lectura())).titulo == "Todo en orden") }

    @Test func nombraSoloLoPeor() {
        let v = Veredicto(Reglas.medidas(lectura(carga: 30, procesador: 0.99, presion: .alta)))
        #expect(v.titulo == "Sobrecargado")
        #expect(v.detalle == "Carga y procesador en nivel alto.")
    }
}
