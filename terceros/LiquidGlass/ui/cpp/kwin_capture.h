#pragma once

// KWin's own screen capture (what Spectacle uses): a monitor stream leaves out every window of the
// app that asks for it, so it shows exactly what lies behind ours. KWin offers both protocols only
// to programs whose .desktop file lists them in X-KDE-Wayland-Interfaces; the runner registers it
// (--desktop-access). The window list that places the capture is in kwin_windows.h.
#include "qwayland-zkde-screencast-unstable-v1.h"

#include <QRect>
#include <QtWaylandClient/QWaylandClientExtensionTemplate>

#include <functional>

namespace lgcapture {

class ScreencastStream : public QtWayland::zkde_screencast_stream_unstable_v1
{
public:
    // `ready` gets the PipeWire object serial, or 0 when KWin refuses or ends the stream.
    explicit ScreencastStream(std::function<void(uint64_t)> ready) : m_ready(std::move(ready)) {}
    ~ScreencastStream() override { if (object()) close(); }
    void abandon() { report(0); }   // KWin never answered

protected:
    void zkde_screencast_stream_unstable_v1_serial(uint32_t hi, uint32_t lo) override
    {
        report((uint64_t(hi) << 32) | lo);
    }
    void zkde_screencast_stream_unstable_v1_failed(const QString &) override { report(0); }
    void zkde_screencast_stream_unstable_v1_closed() override { report(0); }

private:
    void report(uint64_t serial) { if (auto ready = std::exchange(m_ready, nullptr)) ready(serial); }
    std::function<void(uint64_t)> m_ready;
};

class Screencast : public QWaylandClientExtensionTemplate<Screencast>,
                   public QtWayland::zkde_screencast_unstable_v1
{
public:
    Screencast() : QWaylandClientExtensionTemplate(6) { initialize(); }   // 6: PipeWire serials
};

} // namespace lgcapture
