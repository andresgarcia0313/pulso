#include "ubicar.h"

#include <QGuiApplication>
#include <QQuickWindow>
#include <QScreen>

#include <windows.h>
#include <shellapi.h>

void ubicar::mostrar(QQuickWindow *ventana, QPoint ancla)
{
    const QScreen *pantalla = QGuiApplication::screenAt(ancla);
    if (!pantalla)
        pantalla = QGuiApplication::primaryScreen();
    const auto colocar = [ventana, ancla, marco = pantalla->availableGeometry()] {
        ventana->setPosition(esquina(ancla, ventana->size(), marco, 12));
    };
    // Al mostrarse, Windows pone su propio marco y la ventana suelta el margen de la sombra.
    delete ventana->findChild<QObject *>("ajuste", Qt::FindDirectChildrenOnly);
    auto *ajuste = new QObject(ventana);
    ajuste->setObjectName("ajuste");
    QObject::connect(ventana, &QWindow::heightChanged, ajuste, colocar);
    QObject::connect(ventana, &QWindow::widthChanged, ajuste, colocar);
    colocar();
    ventana->show();
    ventana->raise();
    ventana->requestActivate();
}

void ubicar::devolverMemoria()
{
    HeapCompact(GetProcessHeap(), 0);
}

void ubicar::ejecutar(const QString &programa)
{
    // El Administrador de tareas pide elevarse: solo el escritorio puede mostrar ese permiso.
    ShellExecuteW(nullptr, L"open", reinterpret_cast<const wchar_t *>(programa.utf16()), nullptr, nullptr, SW_SHOWNORMAL);
}
