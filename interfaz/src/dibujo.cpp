#include "dibujo.h"
#include "nucleo.h"

#include <QFont>
#include <QPainter>
#include <QSvgRenderer>

namespace {
constexpr int kInicio = 225 * 16, kRecorrido = -270 * 16;   // arco abierto por abajo

QColor color(const QJsonObject &par, bool oscuro) { return QColor(par[oscuro ? "oscuro" : "claro"].toString()); }

void simbolo(QPainter &p, const QRectF &caja, const QString &id, const QColor &fijo, bool oscuro)
{
    const QJsonObject dato = Nucleo::estilo()["iconos"][id].toObject();
    const QColor tinta = fijo.isValid() ? fijo : color(dato, oscuro);
    QSvgRenderer svg(dato["svg"].toString().replace("COLOR", tinta.name()).toUtf8());
    svg.render(&p, caja);
}

void numero(QPainter &p, const QRectF &caja, const QString &texto, qreal alto, const QColor &tinta)
{
    QFont letra = p.font();
    letra.setPixelSize(qMax(6, qRound(alto)));
    letra.setWeight(QFont::DemiBold);
    letra.setFeature("tnum", 1);
    p.setFont(letra);
    p.setPen(tinta);
    p.drawText(caja, Qt::AlignCenter, texto);
}
} // namespace

void dibujo::medidor(QPainter &p, const QRectF &caja, const QJsonObject &m, bool oscuro)
{
    const qreal lado = caja.width(), grosor = lado * 0.115;
    const QString id = m["id"].toString(), nivel = m["nivel"].toString();
    const bool critico = nivel == "Crítico";
    const QColor tinta = color(Nucleo::estilo()["niveles"][nivel].toObject(), oscuro);
    const QColor texto = critico || oscuro ? Qt::white : Qt::black;
    const QRectF aro = caja.adjusted(grosor / 2, grosor / 2, -grosor / 2, -grosor / 2);

    p.setBrush(Qt::NoBrush);
    if (critico) {   // forma distinta, no solo color: disco lleno
        p.setPen(Qt::NoPen);
        p.setBrush(QColor(Nucleo::estilo()["disco_critico"].toString()));
        p.drawEllipse(caja);
    } else {
        QColor via = texto;
        via.setAlphaF(0.22f);
        p.setPen(QPen(via, grosor, Qt::SolidLine, Qt::RoundCap));
        p.drawArc(aro, kInicio, kRecorrido);
        p.setPen(QPen(tinta, grosor, Qt::SolidLine, Qt::RoundCap));
        p.drawArc(aro, kInicio, qRound(kRecorrido * qMax(0.01, m["fraccion"].toDouble())));
    }
    numero(p, caja.adjusted(0, -lado * 0.10, 0, -lado * 0.10), m["corto"].toString(), lado * 0.43, texto);
    const qreal i = lado * 0.34;
    simbolo(p, QRectF(caja.center().x() - i / 2, caja.bottom() - i * 1.02, i, i), id, critico ? Qt::white : QColor(), oscuro);
}

QImage dibujo::franja(const QJsonArray &medidas, qreal lado, qreal separacion, qreal escala, bool oscuro)
{
    const QSizeF medida(medidas.size() * (lado + separacion) + separacion, lado);
    QImage imagen((medida * escala).toSize(), QImage::Format_ARGB32_Premultiplied);
    imagen.setDevicePixelRatio(escala);
    imagen.fill(Qt::transparent);
    QPainter p(&imagen);
    p.setRenderHints(QPainter::Antialiasing | QPainter::TextAntialiasing);
    for (qsizetype i = 0; i < medidas.size(); ++i)
        medidor(p, QRectF(separacion + i * (lado + separacion), 0, lado, lado), medidas[i].toObject(), oscuro);
    return imagen;
}

QJsonObject dibujo::peor(const QJsonArray &medidas)
{
    static const QStringList orden{"Normal", "Alto", "Crítico"};
    QJsonObject elegido;
    for (const auto &dato : medidas) {
        const QJsonObject m = dato.toObject();
        const auto gravedad = orden.indexOf(m["nivel"].toString()), actual = orden.indexOf(elegido["nivel"].toString());
        if (gravedad > actual || (gravedad == actual && gravedad == 0 && m["id"].toString() == "procesador"))
            elegido = m;
    }
    return elegido;
}

QImage dibujo::icono(const QJsonArray &medidas, int pixeles, bool oscuro)
{
    // A 16 píxeles no cabe todo: anillo completo y número grande.
    const QJsonObject m = peor(medidas);
    QImage imagen(pixeles, pixeles, QImage::Format_ARGB32_Premultiplied);
    imagen.fill(Qt::transparent);
    QPainter p(&imagen);
    p.setRenderHints(QPainter::Antialiasing | QPainter::TextAntialiasing);
    const bool critico = m["nivel"].toString() == "Crítico";
    const QColor tinta = color(Nucleo::estilo()["niveles"][m["nivel"].toString()].toObject(), oscuro);
    const qreal grosor = pixeles * 0.12;
    const QRectF aro = QRectF(imagen.rect()).adjusted(grosor / 2, grosor / 2, -grosor / 2, -grosor / 2);
    p.setPen(critico ? Qt::NoPen : QPen(tinta, grosor));
    p.setBrush(critico ? QBrush(QColor(Nucleo::estilo()["disco_critico"].toString())) : Qt::NoBrush);
    p.drawEllipse(aro);
    numero(p, imagen.rect(), m["corto"].toString(), pixeles * 0.58, critico || oscuro ? Qt::white : Qt::black);
    return imagen;
}
