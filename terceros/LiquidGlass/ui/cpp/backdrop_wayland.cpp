// Wayland: blur behind through ext-background-effect-v1, or org_kde_kwin_blur on older Plasma.
// Compositors with neither (GNOME today) make apply() return false; the glass then stays opaque.
#include "backdrop_platform.h"
#include "wayland_blur.h"

#include <QGuiApplication>
#include <QLoggingCategory>
#include <QWindow>
#include <qpa/qplatformwindow_p.h>

#include <memory>
#include <unordered_map>

using namespace lgbackdrop;

namespace {

Q_LOGGING_CATEGORY(lcBackdrop, "liquidglass.backdrop")

struct Managers { ExtBlurManager ext; KdeBlurManager kde; };
struct Effect { std::unique_ptr<ExtBlur> ext; std::unique_ptr<KdeBlur> kde; };

std::unordered_map<QWindow *, Effect> &effects()
{
    static std::unordered_map<QWindow *, Effect> map;
    return map;
}

Managers *managers()
{
    static Managers *instance = []() -> Managers * {
        if (!qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>())
            return nullptr;
        // Effect objects must go before the Wayland connection does.
        QObject::connect(qGuiApp, &QCoreApplication::aboutToQuit, [] { effects().clear(); });
        return new Managers;
    }();
    return instance;
}

} // namespace

bool lgbackdrop::apply(QWindow *window, bool on, const QRect &rect, int radius, bool)
{
    auto *app = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
    auto *native = window->nativeInterface<QNativeInterface::Private::QWaylandWindow>();
    Managers *m = managers();
    const bool ext = m && m->ext.canBlur(), kde = m && m->kde.isActive() && !m->ext.pending();
    if (!app || !native || !native->surface() || !(ext || kde)) {
        qCDebug(lcBackdrop) << "no blur: surface" << (native && native->surface()) << "ext" << ext << "kde" << kde;
        return false;
    }
    // A fresh object per request (surfaces may have been recreated); the KDE blur needs an explicit unset.
    if (auto it = effects().find(window); it != effects().end() && it->second.kde)
        m->kde.unset(native->surface());
    effects().erase(window);
    if (on) {
        wl_region *region = roundedRegion(app->compositor(), rect, radius);
        Effect &effect = effects()[window];
        if (ext) {
            effect.ext = std::make_unique<ExtBlur>(m->ext.get_background_effect(native->surface()));
            effect.ext->set_blur_region(region);
        } else {
            effect.kde = std::make_unique<KdeBlur>(m->kde.create(native->surface()));
            effect.kde->set_region(region);
            effect.kde->commit();
        }
        wl_region_destroy(region);
    }
    window->requestUpdate();   // double-buffered state: it takes effect with the next surface commit
    return on;
}

void lgbackdrop::release(QWindow *window)
{
    effects().erase(window);
}

void lgbackdrop::whenAvailable(QObject *context, const std::function<void()> &retry)
{
    if (Managers *m = managers()) {
        QObject::connect(&m->ext, &QWaylandClientExtension::activeChanged, context, retry);
        QObject::connect(&m->kde, &QWaylandClientExtension::activeChanged, context, retry);
    }
}

bool lgbackdrop::drawsFrame()
{
    return false;
}
