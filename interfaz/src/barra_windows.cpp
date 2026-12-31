#include "barra_windows.h"
#include "franja.h"

#include <windows.h>
#include <shellapi.h>

namespace {
constexpr int kMargen = 6;
Franja *g_franja = nullptr;

UINT mensajePedido()
{
    static const UINT id = RegisterWindowMessageW(L"PulsoAbrir");
    return id;
}

void CALLBACK cambioDeFrente(HWINEVENTHOOK, DWORD, HWND, LONG, LONG, DWORD, DWORD)
{
    if (g_franja)
        g_franja->subir();
}
} // namespace

QRect barra::hueco(int ancho)
{
    QUERY_USER_NOTIFICATION_STATE estado{};
    if (SUCCEEDED(SHQueryUserNotificationState(&estado))
        && (estado == QUNS_BUSY || estado == QUNS_RUNNING_D3D_FULL_SCREEN || estado == QUNS_PRESENTATION_MODE))
        return {};
    HWND barra = FindWindowW(L"Shell_TrayWnd", nullptr);
    HWND bandeja = barra ? FindWindowExW(barra, nullptr, L"TrayNotifyWnd", nullptr) : nullptr;
    RECT b{}, t{};
    if (!bandeja || !IsWindowVisible(barra) || !GetWindowRect(barra, &b) || !GetWindowRect(bandeja, &t))
        return {};
    MONITORINFO monitor{};
    monitor.cbSize = sizeof monitor;
    GetMonitorInfoW(MonitorFromWindow(barra, MONITOR_DEFAULTTOPRIMARY), &monitor);
    const bool escondida = b.top >= monitor.rcMonitor.bottom - 4 || b.bottom <= monitor.rcMonitor.top + 4;
    const int x = t.left - ancho - kMargen;
    if (escondida || b.right - b.left < b.bottom - b.top || x < (b.left + b.right) / 2)
        return {};
    return QRect(x, b.top, ancho, b.bottom - b.top);
}

void barra::poner(WId ventana, const QRect &s)
{
    SetWindowPos(reinterpret_cast<HWND>(ventana), HWND_TOPMOST, s.x(), s.y(), s.width(), s.height(),
                 SWP_NOACTIVATE | SWP_NOOWNERZORDER);
}

void barra::avisarAlCambiarDeFrente(Franja *franja)
{
    g_franja = franja;
    // Al pulsar la barra, Windows la sube por encima de la franja: se corrige en el momento.
    SetWinEventHook(EVENT_SYSTEM_FOREGROUND, EVENT_SYSTEM_FOREGROUND, nullptr, cambioDeFrente, 0, 0,
                    WINEVENT_OUTOFCONTEXT | WINEVENT_SKIPOWNPROCESS);
}

bool barra::esPedido(void *mensaje)
{
    return static_cast<MSG *>(mensaje)->message == mensajePedido();
}

bool barra::unica()
{
    CreateMutexW(nullptr, FALSE, L"Local\\PulsoUnico");   // vive hasta que termina el proceso
    if (GetLastError() != ERROR_ALREADY_EXISTS)
        return true;
    PostMessageW(HWND_BROADCAST, mensajePedido(), 0, 0);
    return false;
}
