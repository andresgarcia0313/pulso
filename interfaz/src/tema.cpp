#include "tema.h"

#include <QGuiApplication>
#include <QSettings>
#include <QStyleHints>
#include <QTimer>

#ifdef Q_OS_WIN
bool tema::barraOscura()
{
    const QSettings ajustes(R"(HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize)",
                            QSettings::NativeFormat);
    return ajustes.value("SystemUsesLightTheme", 1).toInt() == 0;
}

void tema::fijarEnBandeja()
{
    // Windows 11 esconde los iconos nuevos. Anota cada uno en el registro poco después de verlo; se
    // marca visible una sola vez: si la persona lo esconde luego, se respeta.
    QTimer::singleShot(4000, qApp, [] {
        QSettings iconos(R"(HKEY_CURRENT_USER\Control Panel\NotifyIconSettings)", QSettings::NativeFormat);
        for (const QString &grupo : iconos.childGroups()) {
            iconos.beginGroup(grupo);
            if (iconos.value("ExecutablePath").toString().endsWith("pulso.exe", Qt::CaseInsensitive)
                && !iconos.contains("IsPromoted"))
                iconos.setValue("IsPromoted", 1);
            iconos.endGroup();
        }
    });
}
#else
bool tema::barraOscura() { return QGuiApplication::styleHints()->colorScheme() != Qt::ColorScheme::Light; }
void tema::fijarEnBandeja() {}
#endif
