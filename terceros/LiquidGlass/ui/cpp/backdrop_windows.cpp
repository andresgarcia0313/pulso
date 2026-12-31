// Windows 11: the DWM system backdrop (Acrylic) behind the whole window, with system corners and
// shadow. Windows 10 rejects the attribute, so apply() returns false and the glass stays opaque.
#include "backdrop_platform.h"

#include <QObject>
#include <QWindow>

#include <dwmapi.h>

namespace {
// From dwmapi.h in the Windows 11 SDK; spelled out so older MinGW headers also build.
constexpr DWORD kUseImmersiveDarkMode = 20;   // DWMWA_USE_IMMERSIVE_DARK_MODE
constexpr DWORD kCornerPreference = 33;       // DWMWA_WINDOW_CORNER_PREFERENCE
constexpr DWORD kSystemBackdropType = 38;     // DWMWA_SYSTEMBACKDROP_TYPE
constexpr int kRound = 2;                     // DWMWCP_ROUND
constexpr int kNone = 1;                      // DWMSBT_NONE
constexpr int kTransient = 3;                 // DWMSBT_TRANSIENTWINDOW (Acrylic)
} // namespace

bool lgbackdrop::apply(QWindow *window, bool on, const QRect &, int, bool dark)
{
    const auto hwnd = reinterpret_cast<HWND>(window->winId());
    const int type = on ? kTransient : kNone;
    const bool accepted = SUCCEEDED(DwmSetWindowAttribute(hwnd, kSystemBackdropType, &type, sizeof type));
    if (on && accepted) {
        const BOOL darkMode = dark;
        DwmSetWindowAttribute(hwnd, kUseImmersiveDarkMode, &darkMode, sizeof darkMode);
        DwmSetWindowAttribute(hwnd, kCornerPreference, &kRound, sizeof kRound);
    }
    // The backdrop shows through the client area only where the frame is extended over it;
    // Windows 10 rejects the backdrop, and then the frame stays as it was.
    const MARGINS margins = on && accepted ? MARGINS{-1, -1, -1, -1} : MARGINS{0, 0, 0, 0};
    DwmExtendFrameIntoClientArea(hwnd, &margins);
    return on && accepted;
}

void lgbackdrop::release(QWindow *) {}

void lgbackdrop::whenAvailable(QObject *, const std::function<void()> &) {}

bool lgbackdrop::drawsFrame()
{
    return true;
}
