#include "panel.h"
#include "nucleo.h"
#include "ubicar.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QJsonDocument>
#include <QStandardPaths>
#include <QThreadPool>

namespace {
constexpr int kSoltarMs = 60'000, kRebote = 350;
constexpr unsigned kProgramas = 5;
}

Panel::~Panel()
{
    QThreadPool::globalInstance()->waitForDone();
    if (m_ventana)   // al cerrarse avisaría a objetos que ya se están destruyendo
        m_ventana->disconnect(this);
    m_motor.reset();
}

QVariantMap Panel::estilo() const { return Nucleo::estilo().toVariantMap(); }

void Panel::alternar(QPoint ancla)
{
    // Al pulsar el icono la ventana ya se cerró por perder el foco: no hay que reabrirla.
    if (abierto())
        m_ventana->close();
    else if (QDateTime::currentMSecsSinceEpoch() - m_cerrado > kRebote)
        abrir(ancla);
}

void Panel::abrir(QPoint ancla)
{
    m_soltar.stop();
    leerUltimo();
    m_programas.clear();   // los de la vez pasada ya no dicen nada
    emit cambioProgramas();
    if (!m_ventana) {
        m_motor = std::make_unique<QQmlApplicationEngine>();
        m_motor->setInitialProperties({{"puente", QVariant::fromValue(this)}});
        m_motor->loadFromModule("Pulso", "Panel");
        m_ventana = qobject_cast<QQuickWindow *>(m_motor->rootObjects().value(0));
        if (!m_ventana)
            return;
        connect(m_ventana, &QWindow::visibleChanged, this, [this](bool si) { si ? emit visible(true) : ocultado(); });
        m_soltar.setSingleShot(true);
        m_soltar.callOnTimeout(this, [this] {
            m_motor.reset();
            ubicar::devolverMemoria();
        });
    }
    ubicar::mostrar(m_ventana, ancla);
    pedirProgramas();
}

void Panel::ocultado()
{
    m_cerrado = QDateTime::currentMSecsSinceEpoch();
    m_soltar.start(kSoltarMs);
    emit visible(false);
}

void Panel::actualizar(const QByteArray &informe)
{
    m_ultimo = informe;
    if (!abierto())
        return;
    leerUltimo();
    pedirProgramas();
}

void Panel::leerUltimo()
{
    m_informe = QJsonDocument::fromJson(m_ultimo).object().toVariantMap();
    emit cambio();
}

void Panel::pedirProgramas()
{
    if (m_midiendo)
        return;
    m_midiendo = true;
    // La lista compara dos instantes: se mide aparte para no congelar la ventana.
    QThreadPool::globalInstance()->start([this] {
        static Nucleo nucleo;   // m_midiendo garantiza un solo uso a la vez
        const QVariantList lista = nucleo.programas(kProgramas).toVariantList();
        QMetaObject::invokeMethod(this, [this, lista] {
            m_midiendo = false;
            m_programas = lista;
            emit cambioProgramas();
        }, Qt::QueuedConnection);
    });
}

void Panel::abrirMonitor()
{
    for (const char *nombre : {"plasma-systemmonitor", "ksysguard", "gnome-system-monitor", "taskmgr"}) {
        if (const QString ruta = QStandardPaths::findExecutable(nombre); !ruta.isEmpty()) {
            ubicar::ejecutar(ruta);
            break;
        }
    }
    if (m_ventana)
        m_ventana->close();
}

void Panel::salir() { QCoreApplication::exit(0); }
