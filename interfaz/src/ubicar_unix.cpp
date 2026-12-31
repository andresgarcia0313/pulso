#include "ubicar.h"

#include <QGuiApplication>
#include <QProcess>
#include <QQuickWindow>
#include <QScreen>

#ifdef __GLIBC__
#include <malloc.h>
#endif

#ifdef PULSO_WAYLAND
#include "qwayland-plasma-shell.h"
#include <wayland-client-core.h>
#include <QtWaylandClient/QWaylandClientExtension>
#include <qpa/qplatformwindow_p.h>

namespace {
// Wayland no deja que una ventana elija su sitio; Plasma lo permite con su protocolo propio.
class PlasmaShell : public QWaylandClientExtensionTemplate<PlasmaShell>, public QtWayland::org_kde_plasma_shell
{
public:
    static constexpr int kVersion = 8, kBajoElCursor = 7;   // la segunda, desde cuándo existe esa petición
    PlasmaShell() : QWaylandClientExtensionTemplate(kVersion) { initialize(); }
};

void anclarEnPlasma(QQuickWindow *ventana, QPoint sitio, bool conAncla)
{
    static PlasmaShell shell;
    ventana->create();
    auto *nativa = ventana->nativeInterface<QNativeInterface::Private::QWaylandWindow>();
    if (!shell.isActive() || !nativa)
        return;
    const auto preparar = [ventana, sitio, conAncla](wl_surface *superficie) {
        static QtWayland::org_kde_plasma_surface previa;
        if (previa.isInitialized())
            previa.destroy();
        previa.init(shell.get_surface(superficie));
        previa.set_skip_taskbar(1);
        previa.set_skip_switcher(1);
        if (conAncla || wl_proxy_get_version(reinterpret_cast<wl_proxy *>(previa.object())) < PlasmaShell::kBajoElCursor)
            previa.set_position(sitio.x(), sitio.y());
        else
            previa.open_under_cursor();
    };
    // Según la versión de Qt, la superficie nace al crear la ventana o al mostrarla.
    if (nativa->surface())
        preparar(nativa->surface());
    else
        QObject::connect(nativa, &QNativeInterface::Private::QWaylandWindow::surfaceCreated, ventana,
                         [nativa, preparar] { preparar(nativa->surface()); }, Qt::SingleShotConnection);
}
} // namespace
#endif

void ubicar::mostrar(QQuickWindow *ventana, QPoint ancla)
{
    const QScreen *pantalla = ancla.isNull() ? nullptr : QGuiApplication::screenAt(ancla);
    const QRect marco = (pantalla ? pantalla : QGuiApplication::primaryScreen())->geometry();
    const int lado = ventana->property("shadowMargin").toInt();
    const int arriba = ventana->property("topMargin").toInt(), abajo = ventana->property("bottomMargin").toInt();
    const QSize cuerpo = ventana->size() - QSize(2 * lado, arriba + abajo);
    const QPoint punto = pantalla ? ancla : marco.center() - QPoint(0, cuerpo.height() / 2);
    const QPoint sitio = esquina(punto, cuerpo, marco, 8) - QPoint(lado, arriba);
#ifdef PULSO_WAYLAND
    if (qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>())
        anclarEnPlasma(ventana, sitio, pantalla != nullptr);
#endif
    ventana->setPosition(sitio);
    ventana->show();
    ventana->raise();
    ventana->requestActivate();
}

void ubicar::devolverMemoria()
{
#ifdef __GLIBC__
    malloc_trim(0);
#endif
}

void ubicar::ejecutar(const QString &programa) { QProcess::startDetached(programa, {}); }
