#pragma once

#include <QObject>
#include <QPointer>
#include <QQuickWindow>
#include <QRectF>
#include <QtQml/qqmlregistration.h>

// Asks the compositor to blur what lies behind a translucent window: Acrylic on Windows 11 (DWM) and
// the KWin blur protocol on KDE Plasma (Wayland). The compositor does the work, so the app spends no
// GPU on it and stays at zero frames when idle. `active` reports whether the platform accepted, so
// the glass can raise its opacity and stay readable where there is no blur (macOS, X11, GNOME).
class SystemBackdrop : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQuickWindow *window READ window WRITE setWindow NOTIFY changed)
    Q_PROPERTY(bool enabled MEMBER m_enabled WRITE setEnabled NOTIFY changed)
    Q_PROPERTY(QRectF region MEMBER m_region WRITE setRegion NOTIFY changed)   // empty: whole window
    Q_PROPERTY(qreal radius MEMBER m_radius WRITE setRadius NOTIFY changed)
    Q_PROPERTY(bool dark MEMBER m_dark WRITE setDark NOTIFY changed)
    Q_PROPERTY(bool active READ active NOTIFY activeChanged)
    // True where the platform also draws the window shadow and corners (Windows), so QML drops its own.
    Q_PROPERTY(bool systemFrame READ systemFrame CONSTANT)

public:
    explicit SystemBackdrop(QObject *parent = nullptr);
    ~SystemBackdrop() override;

    QQuickWindow *window() const { return m_window; }
    void setWindow(QQuickWindow *window);
    void setEnabled(bool enabled);
    void setRegion(const QRectF &region);
    void setRadius(qreal radius);
    void setDark(bool dark);
    bool active() const { return m_active; }
    static bool systemFrame();

signals:
    void changed();
    void activeChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    void schedule();
    void apply();

    QPointer<QQuickWindow> m_window;
    QRectF m_region;
    qreal m_radius = 0;
    bool m_enabled = true;
    bool m_dark = false;
    bool m_active = false;
    bool m_pending = false;
};
