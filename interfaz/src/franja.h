#pragma once
#include <QAction>
#include <QJsonArray>
#include <QRasterWindow>

// Los seis medidores sobre la barra de tareas de Windows, junto a la bandeja. Es una ventana propia
// que flota encima: no se mete en el explorador, así que no puede trabarlo.
class Franja : public QRasterWindow
{
    Q_OBJECT

public:
    Franja();
    void actualizar(const QJsonArray &medidas, bool oscuro);
    QAction *accionMostrar() { return &m_mostrar; }
    void subir();   // vuelve a quedar por encima de la barra

signals:
    void pulsada(QPoint ancla);
    void pedido();   // se abrió Pulso otra vez desde el menú Inicio
    void menu(QPoint sitio);

protected:
    void paintEvent(QPaintEvent *) override;
    void mousePressEvent(QMouseEvent *) override;
    bool nativeEvent(const QByteArray &, void *mensaje, qintptr *) override;

private:
    void colocar();

    QAction m_mostrar{"Mostrar los medidores en la barra"};
    QJsonArray m_medidas;
    bool m_oscuro = true;
};
