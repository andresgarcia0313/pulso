#pragma once
#include "nucleo.h"
#include "panel.h"

#include <QElapsedTimer>
#include <QMenu>
#include <QSystemTrayIcon>
#include <QTimer>

#ifdef Q_OS_WIN
#include "franja.h"
#endif

// Une el núcleo con lo que se ve. Solo mide cuando alguien mira: la bandeja, la franja, el panel
// o el elemento de Plasma, que pregunta por D-Bus.
class Aplicacion : public QObject
{
    Q_OBJECT

public:
    Aplicacion();

    void arrancar();
    void alternar(QPoint ancla);
    QByteArray estado();   // para quien pregunta desde fuera; reutiliza lo medido hace un instante

private:
    void medir();
    void ajustarReloj();
    void decidirBandeja();
    void pintarBandeja(const QJsonArray &medidas);
    QPoint anclaBandeja() const;

    Nucleo m_nucleo;
    Panel m_panel;
    QMenu m_menu;
    QSystemTrayIcon m_bandeja;
    QTimer m_reloj, m_vigia;
    QElapsedTimer m_medido, m_preguntado;
    QByteArray m_informe;
    QString m_pintado;
#ifdef Q_OS_WIN
    Franja m_franja;
#endif
};
