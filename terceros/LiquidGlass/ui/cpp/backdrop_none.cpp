// Platforms without a compositor blur we can ask for (macOS for now, X11, Wayland builds without
// QtWaylandClient): the window stays translucent and the glass raises its opacity to stay readable.
#include "backdrop_platform.h"

bool lgbackdrop::apply(QWindow *, bool, const QRect &, int, bool)
{
    return false;
}

void lgbackdrop::release(QWindow *) {}

void lgbackdrop::whenAvailable(QObject *, const std::function<void()> &) {}

bool lgbackdrop::drawsFrame()
{
    return false;
}
