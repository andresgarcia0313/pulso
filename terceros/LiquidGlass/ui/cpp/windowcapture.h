#pragma once

#include <QObject>
#include <QString>
#include <QQuickWindow>
#include <QtQml/qqmlregistration.h>

// Saves what the GPU actually rendered for a window. Used by the capture mode and the tests,
// so visual evidence comes from the real scene graph instead of an offscreen re-render.
class WindowCapture : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:
    using QObject::QObject;

    Q_INVOKABLE bool save(QQuickWindow *window, const QString &filePath) const;
};
