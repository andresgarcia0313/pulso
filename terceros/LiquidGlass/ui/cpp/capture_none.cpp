// macOS, X11 and compositors without a capture an app may use: the compositor blur covers these.
#include "capture_platform.h"

bool lgcapture::supported()
{
    return false;
}

void lgcapture::whenSupportChanges(QObject *, std::function<void()>) {}

void lgcapture::grabScreen(QWindow *, QObject *, std::function<void(QImage)> done)
{
    done({});
}

QRect lgcapture::placement(QWindow *)
{
    return {};
}

void lgcapture::whenMoved(QWindow *, QObject *, std::function<void()>) {}
