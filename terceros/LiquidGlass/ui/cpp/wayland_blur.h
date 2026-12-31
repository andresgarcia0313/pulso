#pragma once

// Client side of the two Wayland blur protocols: the standard ext-background-effect-v1 (KWin 6.7+,
// other compositors as they adopt it) and the older org_kde_kwin_blur (Plasma 5 and early Plasma 6).
#include "qwayland-ext-background-effect-v1.h"
#include "qwayland-kde-blur.h"

#include <QRect>
#include <QtWaylandClient/QWaylandClientExtensionTemplate>
#include <wayland-client-protocol.h>

#include <algorithm>
#include <cmath>

namespace lgbackdrop {

class ExtBlurManager : public QWaylandClientExtensionTemplate<ExtBlurManager>,
                       public QtWayland::ext_background_effect_manager_v1
{
public:
    ExtBlurManager() : QWaylandClientExtensionTemplate(1) { initialize(); }
    // Bound but capabilities not yet received: wait rather than fall back to the KDE protocol.
    bool pending() const { return isActive() && !m_known; }
    bool canBlur() const { return isActive() && m_known && (m_flags & capability_blur); }

protected:
    // Arrives after the bind: only now do we know whether blur is offered; tell the waiting windows.
    void ext_background_effect_manager_v1_capabilities(uint32_t flags) override
    {
        m_flags = flags;
        m_known = true;
        emit activeChanged();
    }

private:
    uint32_t m_flags = 0;
    bool m_known = false;
};

class KdeBlurManager : public QWaylandClientExtensionTemplate<KdeBlurManager>,
                       public QtWayland::org_kde_kwin_blur_manager
{
public:
    KdeBlurManager() : QWaylandClientExtensionTemplate(1) { initialize(); }
};

class ExtBlur : public QtWayland::ext_background_effect_surface_v1
{
public:
    using ext_background_effect_surface_v1::ext_background_effect_surface_v1;
    ~ExtBlur() override { destroy(); }
};

class KdeBlur : public QtWayland::org_kde_kwin_blur
{
public:
    using org_kde_kwin_blur::org_kde_kwin_blur;
    ~KdeBlur() override { release(); }
};

// wl_region only holds rectangles: the rounded corners are one-pixel rows inset along the circle.
inline wl_region *roundedRegion(wl_compositor *compositor, const QRect &r, int radius)
{
    wl_region *region = wl_compositor_create_region(compositor);
    const int rr = std::clamp(radius, 0, std::min(r.width(), r.height()) / 2);
    for (int y = 0; y < rr; ++y) {
        const double dy = rr - y - 0.5;
        const int inset = rr - int(std::sqrt(double(rr) * rr - dy * dy));
        wl_region_add(region, r.x() + inset, r.y() + y, r.width() - 2 * inset, 1);
        wl_region_add(region, r.x() + inset, r.y() + r.height() - 1 - y, r.width() - 2 * inset, 1);
    }
    wl_region_add(region, r.x(), r.y() + rr, r.width(), r.height() - 2 * rr);
    return region;
}

} // namespace lgbackdrop
