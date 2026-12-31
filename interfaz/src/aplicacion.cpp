#include "aplicacion.h"
#include "dibujo.h"
#include "tema.h"

#include <QCoreApplication>
#include <QCursor>
#include <QJsonDocument>

namespace {
constexpr int kReciente = 700, kSinPlasma = 10'000;
}

Aplicacion::Aplicacion()
{
    m_menu.addAction("Abrir Pulso", this, [this] { m_panel.abrir(anclaBandeja()); });
#ifdef Q_OS_WIN
    m_menu.addAction(m_franja.accionMostrar());
    connect(&m_franja, &Franja::pulsada, this, &Aplicacion::alternar);
    connect(&m_franja, &Franja::pedido, this, [this] { m_panel.abrir(anclaBandeja()); });
    connect(&m_franja, &Franja::menu, this, [this](QPoint p) { m_menu.popup(p); });
#endif
    m_menu.addAction("Salir de Pulso", qApp, [] { QCoreApplication::exit(0); });
    m_bandeja.setContextMenu(&m_menu);
    connect(&m_bandeja, &QSystemTrayIcon::activated, this, [this](QSystemTrayIcon::ActivationReason como) {
        if (como == QSystemTrayIcon::Trigger)
            alternar(anclaBandeja());
    });
    connect(&m_reloj, &QTimer::timeout, this, &Aplicacion::medir);
    connect(&m_vigia, &QTimer::timeout, this, &Aplicacion::decidirBandeja);
    connect(&m_panel, &Panel::visible, this, &Aplicacion::ajustarReloj);
}

void Aplicacion::arrancar()
{
    m_preguntado.start();
    medir();
#ifdef Q_OS_WIN
    m_bandeja.show();
    tema::fijarEnBandeja();
#else
    m_vigia.start(kSinPlasma);   // si Plasma ya muestra los medidores, sobra otro icono
#endif
    ajustarReloj();
}

void Aplicacion::decidirBandeja()
{
    const bool hacefalta = m_preguntado.elapsed() > kSinPlasma;
    if (hacefalta != m_bandeja.isVisible()) {
        m_bandeja.setVisible(hacefalta);
        ajustarReloj();
    }
}

void Aplicacion::ajustarReloj()
{
    if (m_bandeja.isVisible() || m_panel.abierto())
        m_reloj.start(Nucleo::intervalo());
    else
        m_reloj.stop();
}

void Aplicacion::alternar(QPoint ancla)
{
    if (!m_medido.isValid() || m_medido.elapsed() > kReciente)
        medir();
    m_panel.alternar(ancla);
}

QByteArray Aplicacion::estado()
{
    m_preguntado.start();
    if (!m_medido.isValid() || m_medido.elapsed() > kReciente)
        medir();
    return m_informe;
}

void Aplicacion::medir()
{
    const QByteArray leido = m_nucleo.leer();
    if (leido.isEmpty())
        return;
    m_informe = leido;
    m_medido.start();
    const QJsonArray medidas = QJsonDocument::fromJson(leido)["medidas"].toArray();
    m_panel.actualizar(leido);
    pintarBandeja(medidas);
#ifdef Q_OS_WIN
    m_franja.actualizar(medidas, tema::barraOscura());
#endif
    if (m_reloj.isActive() && m_reloj.interval() != Nucleo::intervalo())
        m_reloj.setInterval(Nucleo::intervalo());   // cambió entre cargador y batería
}

void Aplicacion::pintarBandeja(const QJsonArray &medidas)
{
    const QJsonObject peor = dibujo::peor(medidas);
    const bool oscuro = tema::barraOscura();
    const QString ahora = peor["id"].toString() + peor["corto"].toString() + peor["nivel"].toString() + QChar(oscuro ? 'o' : 'c');
    if (ahora == m_pintado)
        return;
    m_pintado = ahora;
    QIcon icono;
    for (int lado : {16, 20, 24, 32, 48})
        icono.addPixmap(QPixmap::fromImage(dibujo::icono(medidas, lado, oscuro)));
    m_bandeja.setIcon(icono);
    m_bandeja.setToolTip("Pulso: " + peor["nombre"].toString() + ", " + peor["completo"].toString());
}

QPoint Aplicacion::anclaBandeja() const
{
    const QRect caja = m_bandeja.geometry();
    return caja.isValid() && !caja.isEmpty() ? QPoint(caja.center().x(), caja.top()) : QCursor::pos();
}
