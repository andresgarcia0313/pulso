#include "barra_windows.h"

#include <windows.h>
#include <string>

// El Programador de tareas no reabre un programa que se cae. Este proceso mínimo, el mismo .exe sin
// argumentos, abre el verdadero y espera; si termina mal, lo abre otra vez.
int barra::vigilar()
{
    constexpr DWORD kEspera = 2000, kVidaMinima = 30'000;
    constexpr int kIntentos = 5;
    wchar_t ruta[MAX_PATH * 4];
    if (const DWORD largo = GetModuleFileNameW(nullptr, ruta, ARRAYSIZE(ruta)); !largo || largo >= ARRAYSIZE(ruta))
        return 1;
    for (int seguidas = 0; seguidas < kIntentos;) {
        std::wstring orden = L"\"" + std::wstring(ruta) + L"\" --app";
        STARTUPINFOW inicio{};
        inicio.cb = sizeof inicio;
        PROCESS_INFORMATION hijo{};
        if (!CreateProcessW(ruta, orden.data(), nullptr, nullptr, FALSE, 0, nullptr, nullptr, &inicio, &hijo))
            return 1;
        const ULONGLONG desde = GetTickCount64();
        AllowSetForegroundWindow(hijo.dwProcessId);
        CloseHandle(hijo.hThread);
        WaitForSingleObject(hijo.hProcess, INFINITE);
        DWORD codigo = 1;
        GetExitCodeProcess(hijo.hProcess, &codigo);
        CloseHandle(hijo.hProcess);
        if (codigo == 0)   // «Salir de Pulso», o ya había otro abierto
            return 0;
        seguidas = GetTickCount64() - desde < kVidaMinima ? seguidas + 1 : 0;   // no insistir si ni arranca
        Sleep(kEspera);
    }
    return 1;
}
