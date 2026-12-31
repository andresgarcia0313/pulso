#pragma once

// Where the app's own windows are, from KWin's window list (org_kde_plasma_window_management):
// Wayland does not tell a client its global position, and the screen capture needs it.
#include "qwayland-plasma-window-management.h"

#include <QRect>
#include <QtWaylandClient/QWaylandClientExtensionTemplate>

#include <functional>
#include <memory>
#include <vector>

namespace lgcapture {

// One mapped window as KWin sees it: global position of its content (without the server-side
// decoration, when KWin says where that is) and the process that owns it.
class PlasmaWindow : public QtWayland::org_kde_plasma_window
{
public:
    explicit PlasmaWindow(std::function<void(PlasmaWindow *)> changed) : m_changed(std::move(changed)) {}
    ~PlasmaWindow() override { if (object()) destroy(); }
    QRect geometry;
    bool clientKnown = false;   // geometry is the content area, not the frame
    uint32_t pid = 0;
    bool known = false;   // initial state received
    bool gone = false;

protected:
    void org_kde_plasma_window_geometry(int32_t x, int32_t y, uint32_t w, uint32_t h) override
    {
        if (!clientKnown)
            place(QRect(x, y, int(w), int(h)));
    }
    void org_kde_plasma_window_client_geometry(int32_t x, int32_t y, uint32_t w, uint32_t h) override
    {
        clientKnown = true;
        place(QRect(x, y, int(w), int(h)));
    }
    void org_kde_plasma_window_pid_changed(uint32_t value) override { pid = value; }
    void org_kde_plasma_window_initial_state() override { known = true; m_changed(this); }
    void org_kde_plasma_window_unmapped() override { gone = true; m_changed(this); }

private:
    void place(const QRect &rect)
    {
        geometry = rect;
        if (known)
            m_changed(this);
    }
    std::function<void(PlasmaWindow *)> m_changed;
};

// Follows the app's own windows only; others are dropped as soon as their owner is known.
class PlasmaWindows : public QWaylandClientExtensionTemplate<PlasmaWindows>,
                      public QtWayland::org_kde_plasma_window_management
{
    Q_OBJECT
public:
    PlasmaWindows() : QWaylandClientExtensionTemplate(18) { initialize(); }   // 18: client geometry
    // Position of the app window whose size matches `size`, in global logical coordinates.
    QRect placement(const QSize &size) const;

signals:
    void moved();

protected:
    void org_kde_plasma_window_management_window_with_uuid(uint32_t, const QString &uuid) override;

private:
    void prune();
    std::vector<std::unique_ptr<PlasmaWindow>> m_windows;
};

} // namespace lgcapture
