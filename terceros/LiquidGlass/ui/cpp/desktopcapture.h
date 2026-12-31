#pragma once

#include <QPointer>
#include <QQuickItem>
#include <QQuickWindow>
#include <QImage>
#include <QTimer>
#include <QtQml/qqmlregistration.h>

// What lies behind a window, as a texture the glass refracts (lens, dispersion, blur) like any
// other backdrop. Where the platform lets an app read it: KDE Plasma through KWin's own capture,
// Windows 10 2004+ by excluding the window from a desktop copy. Elsewhere `supported` stays false
// and the window keeps the compositor blur.
// The whole screen is captured only when the window is shown, activated or resized (and every
// `interval` ms if set). Moving the window just shows another part of the same texture, so a drag
// costs no capture and an idle window renders no frames. Item.enabled turns it off.
class DesktopCapture : public QQuickItem
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool supported READ supported NOTIFY supportedChanged)
    Q_PROPERTY(int interval READ interval WRITE setInterval NOTIFY intervalChanged)   // 0: only on changes
    Q_PROPERTY(bool ready READ ready NOTIFY readyChanged)
    Q_PROPERTY(qreal radius READ radius WRITE setRadius NOTIFY radiusChanged)   // rounded like the body

public:
    explicit DesktopCapture(QQuickItem *parent = nullptr);

    static bool supported();
    int interval() const { return m_periodic.interval(); }
    void setInterval(int ms);
    bool ready() const { return !m_frameSize.isEmpty(); }
    qreal radius() const { return m_radius; }
    void setRadius(qreal radius);

    Q_INVOKABLE void refresh();

signals:
    void supportedChanged();
    void intervalChanged();
    void readyChanged();
    void radiusChanged();

protected:
    QSGNode *updatePaintNode(QSGNode *old, UpdatePaintNodeData *) override;
    void itemChange(ItemChange change, const ItemChangeData &data) override;

private:
    void watch(QQuickWindow *window);
    void schedule();
    void adopt(const QImage &screen);

    QPointer<QQuickWindow> m_window;
    QImage m_pending;      // a new capture waiting for upload; released once it is a texture
    QSize m_frameSize;     // size of the capture on the GPU
    QTimer m_settle;       // waits for a resize or activation to settle before capturing
    QTimer m_periodic;
    qreal m_radius = 0;
    bool m_busy = false;
};
