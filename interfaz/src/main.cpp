#include "aplicacion.h"
#include "nucleo.h"

#include <QApplication>
#include <QtQml/QQmlExtensionPlugin>
#include <cstring>

#ifdef Q_OS_WIN
#include "barra_windows.h"
#elif defined(PULSO_DBUS)
#include "servicio_dbus.h"
#endif

Q_IMPORT_QML_PLUGIN(LiquidGlassPlugin)
Q_IMPORT_QML_PLUGIN(PulsoPlugin)

int main(int argc, char *argv[])
{
    if (argc > 1 && !std::strcmp(argv[1], "--mcp"))
        return Nucleo::atenderMcp();   // sin ventanas: sirve también por ssh

#ifdef Q_OS_WIN
    if (argc < 2)
        return barra::vigilar();   // en Linux lo hace systemd
#endif
    QApplication app(argc, argv);
    QApplication::setOrganizationName("andres");
    QApplication::setApplicationName("Pulso");
    QApplication::setApplicationVersion(PULSO_VERSION);
    QApplication::setDesktopFileName("co.andres.Pulso");
    QApplication::setQuitOnLastWindowClosed(false);
#ifdef Q_OS_WIN
    if (!barra::unica())
        return 0;
#endif
    Aplicacion pulso;
#ifdef PULSO_DBUS
    ServicioDbus servicio(pulso);
    if (!servicio.publicar())
        return 0;
#endif
    pulso.arrancar();
    return QApplication::exec();
}
