// Pruebas de la interfaz con datos inventados. Con PULSO_FOTOS=<carpeta> guarda las imágenes.
#include "aplicacion.h"
#include "dibujo.h"
#include "ubicar.h"

#include <QJsonDocument>
#include <QSignalSpy>
#include <QtQml/QQmlExtensionPlugin>
#include <QtTest>

Q_IMPORT_QML_PLUGIN(LiquidGlassPlugin)
Q_IMPORT_QML_PLUGIN(PulsoPlugin)

namespace {
QJsonObject medida(const char *id, const char *nombre, double f, const char *corto, const char *completo, const char *nivel)
{
    return {{"id", id}, {"nombre", nombre}, {"fraccion", f}, {"corto", corto}, {"completo", completo}, {"nivel", nivel}};
}
QJsonArray medidas(const char *carga = "Alto", const char *memoria = "Crítico")
{
    return {medida("temperatura", "Temperatura", .36, "55", "55 °C", "Normal"),
            medida("carga", "Carga", .75, "15", "15, ideal hasta 12", carga),
            medida("procesador", "Procesador", .42, "42", "42 % en uso", "Normal"),
            medida("memoria", "Memoria", .97, "97", "14,9 de 15,3 GB", memoria),
            medida("virtual", "Memoria virtual", .14, "2", "2,2 GB", "Normal"),
            medida("disco", "Disco", .79, "79", "45 GB libres", "Normal")};
}
void foto(const QImage &imagen, const QString &nombre)
{
    if (const QString carpeta = qEnvironmentVariable("PULSO_FOTOS"); !carpeta.isEmpty())
        QVERIFY(imagen.save(carpeta + "/" + nombre + ".png"));
}
} // namespace

class Pruebas : public QObject
{
    Q_OBJECT
private slots:
    void elNucleoRespondeYSuEstiloTieneTodo()
    {
        Nucleo n;
        const auto informe = QJsonDocument::fromJson(n.leer()).object();
        QCOMPARE(informe["medidas"].toArray().size(), 6);
        for (const QJsonValue m : informe["medidas"].toArray())
            QVERIFY(Nucleo::estilo()["iconos"][m["id"].toString()]["svg"].toString().contains("COLOR"));
        QVERIFY(n.programas(3).size() <= 3);
    }

    void laBandejaMuestraLoPeor()
    {
        QCOMPARE(dibujo::peor(medidas())["id"].toString(), "memoria");
        QCOMPARE(dibujo::peor(medidas("Alto", "Normal"))["id"].toString(), "carga");
        QCOMPARE(dibujo::peor(medidas("Normal", "Normal"))["id"].toString(), "procesador");
        QVERIFY(dibujo::peor({}).isEmpty());
    }

    void laVentanaSiempreCabe()
    {
        const QRect pantalla(0, 0, 1366, 720);
        const QSize cuerpo(372, 480);
        for (QPoint ancla : {QPoint(0, 0), QPoint(1366, 0), QPoint(1300, 720), QPoint(20, 720), QPoint(683, 0)}) {
            const QRect caja(ubicar::esquina(ancla, cuerpo, pantalla, 8), cuerpo);
            QVERIFY2(pantalla.contains(caja), qPrintable(QDebug::toString(caja)));
        }
        QCOMPARE(ubicar::esquina({683, 40}, cuerpo, pantalla, 8), QPoint(497, 48));
    }

    void losMedidoresSePintan()
    {
        for (bool oscuro : {true, false}) {
            const QImage franja = dibujo::franja(medidas(), 32, 7, 3, oscuro);
            QCOMPARE(franja.size(), QSize(723, 96));
            QVERIFY(franja.pixelColor((7 + 3 * 39 + 5) * 3, 48).red() > 150);   // disco rojo de la memoria
            foto(franja, oscuro ? "franja-oscura" : "franja-clara");
        }
        foto(dibujo::icono(medidas(), 32, true), "icono-critico");
        foto(dibujo::icono(medidas("Normal", "Normal"), 32, true), "icono-normal");
    }

    void elPanelAbreMuestraYSeCierra()
    {
        Panel panel;
        const QJsonObject informe{{"veredicto", "Sobrecargado"}, {"detalle", "Memoria en nivel alto."},
                                  {"nivel", "Crítico"}, {"medidas", medidas()}};
        QTest::failOnWarning(QRegularExpression("(TypeError|ReferenceError|Unable to assign|is not a)"));
        panel.actualizar(QJsonDocument(informe).toJson());
        panel.abrir({400, 0});
        QVERIFY(panel.abierto());
        QTRY_VERIFY_WITH_TIMEOUT(panel.programas().size() > 0, 8000);
        QTest::qWait(300);
        auto *ventana = qobject_cast<QQuickWindow *>(QGuiApplication::topLevelWindows().value(0));
        QVERIFY(ventana && ventana->height() > 300);
        foto(ventana->grabWindow(), "panel");
        panel.alternar({400, 0});
        QVERIFY(!panel.abierto());
        panel.alternar({400, 0});   // mismo clic que lo cerró: no se reabre
        QVERIFY(!panel.abierto());
    }

    void salirConElPanelAbiertoNoRompeNada()
    {
        const QJsonObject informe{{"veredicto", "Todo en orden"}, {"detalle", "Bien."}, {"nivel", "Normal"}, {"medidas", medidas()}};
        int avisos = 0;
        {
            Panel panel;
            connect(&panel, &Panel::visible, this, [&avisos] { ++avisos; });
            panel.actualizar(QJsonDocument(informe).toJson());
            panel.abrir({400, 0});
            QVERIFY(panel.abierto());
            QCOMPARE(avisos, 1);
        }
        QCOMPARE(avisos, 1);   // al destruirse no avisa a nadie: quien escucha ya puede no existir
    }

    void alReabrirMuestraLoUltimoMedido()
    {
        Panel panel;
        const auto con = [](const char *v) { return QJsonDocument(QJsonObject{{"veredicto", v}, {"detalle", ""}, {"nivel", "Normal"}, {"medidas", medidas()}}).toJson(); };
        panel.actualizar(con("viejo"));
        panel.actualizar(con("nuevo"));   // llegó con el panel cerrado
        panel.abrir({400, 0});
        QCOMPARE(panel.informe()["veredicto"].toString(), "nuevo");
    }
};

QTEST_MAIN(Pruebas)
#include "pruebas.moc"
