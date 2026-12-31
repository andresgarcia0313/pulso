#pragma once
#include <QRect>
#include <QWindow>

class Franja;

// Trato con la barra de tareas de Windows. Todo en píxeles físicos.
namespace barra {
QRect hueco(int ancho);                      // sitio a la izquierda de la bandeja; vacío si no se debe ver
void poner(WId ventana, const QRect &sitio);
void avisarAlCambiarDeFrente(Franja *franja);
bool esPedido(void *mensaje);
int vigilar();                               // abre Pulso y lo vuelve a abrir si se cae
bool unica();                                // falso si ya hay otro Pulso; le pide abrirse
}
