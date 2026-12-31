#pragma once
#include "aplicacion.h"
#include "nucleo.h"

#include <QDBusConnection>
#include <QDBusMessage>

// Lo que consulta el elemento de Plasma (kde/plasmoide).
class ServicioDbus : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "co.andres.Pulso1")

public:
    explicit ServicioDbus(Aplicacion &app) : m_app(app) {}

    // Falso si ya hay otro Pulso; en ese caso le pide abrirse.
    bool publicar()
    {
        auto bus = QDBusConnection::sessionBus();
        bus.registerObject("/co/andres/Pulso", this, QDBusConnection::ExportAllSlots);
        if (!bus.isConnected() || bus.registerService("co.andres.Pulso"))
            return true;
        auto pedido = QDBusMessage::createMethodCall("co.andres.Pulso", "/co/andres/Pulso", "co.andres.Pulso1", "Alternar");
        pedido << 0 << 0;
        bus.call(pedido);
        return false;
    }

public slots:
    QString Estado() { return QString::fromUtf8(m_app.estado()); }
    QString Estilo() { return QString::fromUtf8(Nucleo::estiloJson()); }
    int Intervalo() { return Nucleo::intervalo(); }
    void Alternar(int x, int y) { m_app.alternar({x, y}); }

private:
    Aplicacion &m_app;
};
