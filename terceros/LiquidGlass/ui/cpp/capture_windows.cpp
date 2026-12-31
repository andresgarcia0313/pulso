// Windows 10 2004+: WDA_EXCLUDEFROMCAPTURE takes the window out of desktop copies, so a copy of the
// screen shows what lies behind it. The flag is set only around the copy: the app stays visible to
// screenshots and screen sharing the rest of the time.
#include "capture_platform.h"

#include <QGuiApplication>
#include <QPixmap>
#include <QScreen>
#include <QWindow>

#include <dwmapi.h>
#include <windows.h>

namespace {
constexpr DWORD kExcludeFromCapture = 0x11;   // WDA_EXCLUDEFROMCAPTURE, spelled out for older headers
}

bool lgcapture::supported()
{
    // The flag exists since build 19041 (version 2004); older builds would show the window black.
    using RtlGetVersion = LONG(WINAPI *)(OSVERSIONINFOW *);
    static const bool ok = [] {
        OSVERSIONINFOW info{sizeof info};
        auto fn = reinterpret_cast<RtlGetVersion>(GetProcAddress(GetModuleHandleW(L"ntdll.dll"), "RtlGetVersion"));
        return fn && fn(&info) == 0 && info.dwBuildNumber >= 19041;
    }();
    return ok;
}

void lgcapture::whenSupportChanges(QObject *, std::function<void()>) {}

void lgcapture::grabScreen(QWindow *window, QObject *, std::function<void(QImage)> done)
{
    QScreen *screen = window->screen();
    const auto hwnd = reinterpret_cast<HWND>(window->winId());
    if (!screen || !SetWindowDisplayAffinity(hwnd, kExcludeFromCapture))
        return done({});
    DwmFlush();   // the next composed frame is the one without the window
    const QImage image = screen->grabWindow(0).toImage();
    SetWindowDisplayAffinity(hwnd, WDA_NONE);
    done(image);
}

QRect lgcapture::placement(QWindow *window)
{
    QScreen *screen = window->screen();
    return screen ? window->geometry().translated(-screen->geometry().topLeft()) : QRect();
}

void lgcapture::whenMoved(QWindow *window, QObject *context, std::function<void()> moved)
{
    QObject::connect(window, &QWindow::xChanged, context, moved);
    QObject::connect(window, &QWindow::yChanged, context, moved);
}
