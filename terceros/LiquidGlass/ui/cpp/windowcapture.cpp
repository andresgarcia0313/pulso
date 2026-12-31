#include "windowcapture.h"

#include <QDir>
#include <QFileInfo>
#include <QImage>


bool WindowCapture::save(QQuickWindow *window, const QString &filePath) const
{
    if (!window)
        return false;
    QDir().mkpath(QFileInfo(filePath).absolutePath());
    return window->grabWindow().save(filePath);
}
