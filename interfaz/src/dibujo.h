#pragma once
#include <QImage>
#include <QJsonObject>

// Medidores pintados sin motor gráfico: franja de la barra de tareas e icono de la bandeja.
namespace dibujo {
void medidor(QPainter &p, const QRectF &caja, const QJsonObject &medida, bool oscuro);
QImage franja(const QJsonArray &medidas, qreal lado, qreal separacion, qreal escala, bool oscuro);
// Un solo medidor, el que esté peor; si todo va bien, el procesador.
QImage icono(const QJsonArray &medidas, int pixeles, bool oscuro);
QJsonObject peor(const QJsonArray &medidas);
}
