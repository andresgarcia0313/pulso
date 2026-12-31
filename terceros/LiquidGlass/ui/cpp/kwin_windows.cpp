#include "kwin_windows.h"

#include <unistd.h>

using namespace lgcapture;

QRect PlasmaWindows::placement(const QSize &size) const
{
    const auto own = uint32_t(getpid());
    QRect best;
    for (const auto &w : m_windows) {
        if (w->known && !w->gone && w->pid == own && (best.isNull() || w->geometry.size() == size))
            best = w->geometry;
    }
    return best;
}

void PlasmaWindows::org_kde_plasma_window_management_window_with_uuid(uint32_t, const QString &uuid)
{
    auto window = std::make_unique<PlasmaWindow>([this](PlasmaWindow *w) {
        if (w->pid == uint32_t(getpid()) && !w->gone)
            emit moved();
        else   // not ours, or closed: drop it once this event has been handled
            QMetaObject::invokeMethod(this, &PlasmaWindows::prune, Qt::QueuedConnection);
    });
    window->init(get_window_by_uuid(uuid));
    m_windows.push_back(std::move(window));
}

void PlasmaWindows::prune()
{
    std::erase_if(m_windows, [own = uint32_t(getpid())](const auto &w) { return w->gone || (w->known && w->pid != own); });
}
