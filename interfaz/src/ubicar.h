#pragma once
#include <QPoint>
#include <QRect>
#include <QString>

class QQuickWindow;

// Lo que cada escritorio hace a su manera: poner la ventana junto a la barra y abrir programas.
namespace ubicar {
void mostrar(QQuickWindow *ventana, QPoint ancla);
void devolverMemoria();   // tras soltar el motor gráfico
void ejecutar(const QString &programa);
// Esquina de la ventana para que su cuerpo (sin el margen de la sombra) quede junto al ancla y
// dentro de la pantalla.
QPoint esquina(QPoint ancla, QSize cuerpo, QRect pantalla, int separacion);
}
