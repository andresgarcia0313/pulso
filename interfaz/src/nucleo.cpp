#include "nucleo.h"

#include <QJsonDocument>

extern "C" {
Pulso *pulso_crear();
char *pulso_leer(Pulso *);
char *pulso_programas(Pulso *, uint32_t);
char *pulso_estilo();
uint32_t pulso_intervalo_ms();
int32_t pulso_mcp();
void pulso_soltar(char *);
void pulso_destruir(Pulso *);
}

namespace {
QByteArray tomar(char *dato)
{
    const QByteArray copia(dato);
    pulso_soltar(dato);
    return copia;
}
} // namespace

void Nucleo::Destruir::operator()(Pulso *p) const { pulso_destruir(p); }

Nucleo::Nucleo() : m_pulso(pulso_crear()) {}

QByteArray Nucleo::leer() { return tomar(pulso_leer(m_pulso.get())); }

QJsonArray Nucleo::programas(unsigned maximo)
{
    return QJsonDocument::fromJson(tomar(pulso_programas(m_pulso.get(), maximo))).array();
}

QByteArray Nucleo::estiloJson()
{
    static const QByteArray json = tomar(pulso_estilo());
    return json;
}

const QJsonObject &Nucleo::estilo()
{
    static const QJsonObject estilo = QJsonDocument::fromJson(estiloJson()).object();
    return estilo;
}

int Nucleo::intervalo() { return int(pulso_intervalo_ms()); }

int Nucleo::atenderMcp() { return pulso_mcp(); }
