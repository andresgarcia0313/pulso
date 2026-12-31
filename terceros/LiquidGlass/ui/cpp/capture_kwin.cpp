// KDE Plasma (Wayland): a single frame of KWin's monitor stream, which already leaves out this
// app's windows, read through PipeWire. Other Wayland compositors keep the compositor blur.
#include "capture_platform.h"
#include "kwin_capture.h"
#include "kwin_windows.h"
#include "pipewire_frame.h"

#include <QGuiApplication>
#include <QPointer>
#include <QScreen>
#include <QTimer>
#include <QWindow>

#include <unistd.h>

using namespace lgcapture;

namespace {

struct Kwin
{
    Screencast screencast;
    PlasmaWindows windows;
};

Kwin *kwin()
{
    static Kwin *instance = []() -> Kwin * {
        return qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>() ? new Kwin : nullptr;
    }();
    return instance;
}

} // namespace

bool lgcapture::supported()
{
    const Kwin *k = kwin();
    return k && k->screencast.isActive() && k->windows.isActive();
}

void lgcapture::whenSupportChanges(QObject *context, std::function<void()> changed)
{
    if (Kwin *k = kwin()) {
        QObject::connect(&k->screencast, &QWaylandClientExtension::activeChanged, context, changed);
        QObject::connect(&k->windows, &QWaylandClientExtension::activeChanged, context, changed);
    }
}

void lgcapture::grabScreen(QWindow *window, QObject *context, std::function<void(QImage)> done)
{
    QScreen *screen = window->screen();
    auto *native = screen ? screen->nativeInterface<QNativeInterface::QWaylandScreen>() : nullptr;
    if (!supported() || !native)
        return done({});
    // The stream lives until its single frame arrives; it is released outside its own callback.
    auto stream = std::make_shared<std::unique_ptr<ScreencastStream>>();
    *stream = std::make_unique<ScreencastStream>([stream, guard = QPointer(context), done](uint64_t serial) {
        auto release = [stream] { QTimer::singleShot(0, qApp, [stream] { stream->reset(); }); };
        if (!serial) {
            release();
            if (guard)
                done({});
            return;
        }
        lgpipewire::grabFrame(serial, [release, guard, done](QImage image) {
            release();
            if (guard)
                done(image);
        });
    });
    (*stream)->init(kwin()->screencast.stream_output(native->output(), Screencast::pointer_hidden));
    QTimer::singleShot(2000, qApp, [weak = std::weak_ptr(stream)] {
        if (const auto alive = weak.lock(); alive && *alive)
            (*alive)->abandon();   // no-op once KWin has answered
    });
}

QRect lgcapture::placement(QWindow *window)
{
    const Kwin *k = kwin();
    const QRect global = k && window->screen() ? k->windows.placement(window->size()) : QRect();
    return global.isNull() ? QRect() : global.translated(-window->screen()->geometry().topLeft());
}

void lgcapture::whenMoved(QWindow *, QObject *context, std::function<void()> moved)
{
    if (Kwin *k = kwin())
        QObject::connect(&k->windows, &PlasmaWindows::moved, context, moved);
}
