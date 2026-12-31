#include "franja.h"
#include "dibujo.h"
#include "barra_windows.h"

#include <QMouseEvent>
#include <QPainter>
#include <QSettings>

namespace {
constexpr qreal kLado = 32, kSeparacion = 7;
}

Franja::Franja()
{
    setFlags(Qt::Tool | Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::WindowDoesNotAcceptFocus
             | Qt::NoDropShadowWindowHint);
    QSurfaceFormat formato = format();
    formato.setAlphaBufferSize(8);
    setFormat(formato);
    setTitle("Pulso - medidores");
    m_mostrar.setCheckable(true);
    m_mostrar.setChecked(QSettings().value("franja", true).toBool());
    connect(&m_mostrar, &QAction::toggled, this, [this](bool si) {
        QSettings().setValue("franja", si);
        colocar();
    });
    create();
    barra::avisarAlCambiarDeFrente(this);
}

void Franja::actualizar(const QJsonArray &medidas, bool oscuro)
{
    const bool cambio = medidas != m_medidas || oscuro != m_oscuro;
    m_medidas = medidas;
    m_oscuro = oscuro;
    colocar();
    if (cambio && isVisible())
        update();
}

void Franja::colocar()
{
    const qreal escala = devicePixelRatio();
    const int ancho = qCeil((m_medidas.size() * (kLado + kSeparacion) + kSeparacion) * escala);
    const QRect sitio = m_mostrar.isChecked() ? barra::hueco(ancho) : QRect();
    if (sitio.isEmpty()) {   // barra escondida, programa a pantalla completa o sin espacio
        hide();
        return;
    }
    if (!isVisible())
        show();
    barra::poner(winId(), sitio);
}

void Franja::subir()
{
    if (isVisible())
        colocar();
}

void Franja::paintEvent(QPaintEvent *)
{
    QPainter p(this);
    p.setCompositionMode(QPainter::CompositionMode_Source);
    p.fillRect(QRect({}, size()), QColor(0, 0, 0, 1));   // casi invisible, pero recibe el clic
    p.setCompositionMode(QPainter::CompositionMode_SourceOver);
    const QImage imagen = dibujo::franja(m_medidas, kLado, kSeparacion, devicePixelRatio(), m_oscuro);
    p.drawImage(QPointF(0, (height() - kLado) / 2), imagen);
}

void Franja::mousePressEvent(QMouseEvent *e)
{
    const QPoint ancla = mapToGlobal(QPoint(width() / 2, 0));
    if (e->button() == Qt::RightButton)
        emit menu(e->globalPosition().toPoint());
    else if (e->button() == Qt::LeftButton)
        emit pulsada(ancla);
}

bool Franja::nativeEvent(const QByteArray &, void *mensaje, qintptr *)
{
    if (barra::esPedido(mensaje))
        emit pedido();
    return false;
}
