#pragma once
#include <QJsonArray>
#include <QObject>
#include <QPointer>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QTimer>
#include <memory>

// Ventana de detalle con LiquidGlass. Se crea al abrirla y se suelta al rato de cerrarla,
// para que Pulso no gaste memoria gráfica mientras nadie la mira.
class Panel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap informe READ informe NOTIFY cambio)
    Q_PROPERTY(QVariantList programas READ programas NOTIFY cambioProgramas)
    Q_PROPERTY(QVariantMap estilo READ estilo CONSTANT)

public:
    using QObject::QObject;
    ~Panel() override;

    bool abierto() const { return m_ventana && m_ventana->isVisible(); }
    // `ancla`: punto del borde de la barra bajo o sobre el cual se abre, en coordenadas de pantalla.
    void alternar(QPoint ancla);
    void abrir(QPoint ancla);
    void actualizar(const QByteArray &informe);

    QVariantMap informe() const { return m_informe; }
    QVariantList programas() const { return m_programas; }
    QVariantMap estilo() const;

    Q_INVOKABLE void abrirMonitor();
    Q_INVOKABLE void salir();

signals:
    void cambio();
    void cambioProgramas();
    void visible(bool abierto);

private:
    void leerUltimo();
    void pedirProgramas();
    void ocultado();

    std::unique_ptr<QQmlApplicationEngine> m_motor;
    QPointer<QQuickWindow> m_ventana;
    QTimer m_soltar;
    QByteArray m_ultimo;   // se interpreta solo si alguien mira
    QVariantMap m_informe;
    QVariantList m_programas;
    qint64 m_cerrado = 0;
    bool m_midiendo = false;
};
