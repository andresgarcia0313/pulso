#include "systembackdrop.h"
#include "backdrop_platform.h"

#include <QEvent>
#include <QPlatformSurfaceEvent>
#include <QTimer>

SystemBackdrop::SystemBackdrop(QObject *parent) : QObject(parent)
{
    lgbackdrop::whenAvailable(this, [this] { schedule(); });
}

SystemBackdrop::~SystemBackdrop()
{
    if (m_window)
        lgbackdrop::release(m_window);
}

void SystemBackdrop::setWindow(QQuickWindow *window)
{
    if (window == m_window)
        return;
    if (m_window) {
        m_window->removeEventFilter(this);
        lgbackdrop::release(m_window);
    }
    m_window = window;
    if (m_window) {
        m_window->installEventFilter(this);
        connect(m_window, &QObject::destroyed, this, [window] { lgbackdrop::release(window); });
    }
    emit changed();
    schedule();
}

void SystemBackdrop::setEnabled(bool enabled)
{
    if (std::exchange(m_enabled, enabled) != enabled) { emit changed(); schedule(); }
}

void SystemBackdrop::setRegion(const QRectF &region)
{
    if (std::exchange(m_region, region) != region) { emit changed(); schedule(); }
}

void SystemBackdrop::setRadius(qreal radius)
{
    if (!qFuzzyCompare(std::exchange(m_radius, radius), radius)) { emit changed(); schedule(); }
}

void SystemBackdrop::setDark(bool dark)
{
    if (std::exchange(m_dark, dark) != dark) { emit changed(); schedule(); }
}

bool SystemBackdrop::systemFrame()
{
    return lgbackdrop::drawsFrame();
}

bool SystemBackdrop::eventFilter(QObject *watched, QEvent *event)
{
    // A new native surface (first show, or shown again after hiding) starts without blur.
    if (event->type() == QEvent::Expose
        || (event->type() == QEvent::PlatformSurface
            && static_cast<QPlatformSurfaceEvent *>(event)->surfaceEventType()
                   == QPlatformSurfaceEvent::SurfaceCreated))
        schedule();
    return QObject::eventFilter(watched, event);
}

// Coalesces bursts (resize sends a region per pixel) into one request per event loop turn.
void SystemBackdrop::schedule()
{
    if (!std::exchange(m_pending, true))
        QTimer::singleShot(0, this, &SystemBackdrop::apply);
}

void SystemBackdrop::apply()
{
    m_pending = false;
    if (!m_enabled && !m_active)
        return;   // never applied: leave windows that do not ask for blur untouched
    bool active = false;
    if (m_window && m_window->handle()) {
        // Logical coordinates: Wayland regions use them and DWM blurs the whole window anyway.
        const QRectF area = m_region.isEmpty() ? QRectF(QPointF(), m_window->size()) : m_region;
        active = lgbackdrop::apply(m_window, m_enabled, area.toAlignedRect(), qRound(m_radius), m_dark);
    }
    if (std::exchange(m_active, active) != active)
        emit activeChanged();
}
