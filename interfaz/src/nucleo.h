#pragma once
#include <QJsonArray>
#include <QJsonObject>
#include <memory>

struct Pulso;

// Puerta al núcleo en Rust (nucleo/src/interfaz_c.rs). Cada instancia se usa desde un solo hilo.
class Nucleo
{
public:
    Nucleo();
    QByteArray leer();
    QJsonArray programas(unsigned maximo);

    static const QJsonObject &estilo();
    static QByteArray estiloJson();
    static int intervalo();
    static int atenderMcp();

private:
    struct Destruir { void operator()(Pulso *p) const; };
    std::unique_ptr<Pulso, Destruir> m_pulso;
};
