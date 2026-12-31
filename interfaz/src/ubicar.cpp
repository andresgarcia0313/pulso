#include "ubicar.h"

QPoint ubicar::esquina(QPoint ancla, QSize cuerpo, QRect pantalla, int separacion)
{
    const bool abajo = ancla.y() > pantalla.center().y();   // barra inferior: la ventana sube
    const int y = abajo ? ancla.y() - separacion - cuerpo.height() : ancla.y() + separacion;
    const auto dentro = [](int valor, int minimo, int maximo) { return qMax(minimo, qMin(valor, maximo)); };
    return {dentro(ancla.x() - cuerpo.width() / 2, pantalla.left() + separacion,
                   pantalla.right() + 1 - separacion - cuerpo.width()),
            dentro(y, pantalla.top() + separacion, pantalla.bottom() + 1 - separacion - cuerpo.height())};
}
