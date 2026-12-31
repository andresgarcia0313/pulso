#ifndef CSENSORHID_H
#define CSENSORHID_H
/// Temperatura del punto más caliente del chip en °C, sin permisos de administrador.
/// Devuelve un valor negativo si este Mac no expone los sensores.
double temperatura_chip(void);
#endif
