#include "desktopcapture.h"
#include "capture_platform.h"
#include "capturenode.h"

#include <QScreen>

DesktopCapture::DesktopCapture(QQuickItem *parent) : QQuickItem(parent)
{
    setFlag(ItemHasContents);
    m_settle.setSingleShot(true);
    m_settle.setInterval(120);
    connect(&m_settle, &QTimer::timeout, this, &DesktopCapture::refresh);
    connect(&m_periodic, &QTimer::timeout, this, &DesktopCapture::refresh);
    connect(this, &QQuickItem::enabledChanged, this, &DesktopCapture::schedule);
    lgcapture::whenSupportChanges(this, [this] {
        emit supportedChanged();
        schedule();
    });
}

bool DesktopCapture::supported()
{
    return lgcapture::supported();
}

void DesktopCapture::setInterval(int ms)
{
    if (ms == m_periodic.interval())
        return;
    m_periodic.setInterval(ms);
    if (ms > 0)
        m_periodic.start();
    else
        m_periodic.stop();
    emit intervalChanged();
}

void DesktopCapture::setRadius(qreal radius)
{
    if (qFuzzyCompare(radius, m_radius))
        return;
    m_radius = radius;
    update();
    emit radiusChanged();
}

void DesktopCapture::itemChange(ItemChange change, const ItemChangeData &data)
{
    if (change == ItemSceneChange)
        watch(data.window);
    QQuickItem::itemChange(change, data);
}

void DesktopCapture::watch(QQuickWindow *window)
{
    if (m_window)
        disconnect(m_window, nullptr, this, nullptr);
    m_window = window;
    if (!m_window)
        return;
    for (auto signal : {&QWindow::widthChanged, &QWindow::heightChanged})
        connect(m_window, signal, this, &DesktopCapture::schedule);
    connect(m_window, &QWindow::activeChanged, this, &DesktopCapture::schedule);
    connect(m_window, &QWindow::visibleChanged, this, &DesktopCapture::schedule);
    connect(m_window, &QWindow::screenChanged, this, &DesktopCapture::schedule);
    lgcapture::whenMoved(m_window, this, [this] { update(); });   // same texture, another part of it
    schedule();
}

void DesktopCapture::schedule()
{
    if (isEnabled() && supported())
        m_settle.start();   // restarts while the window keeps changing
}

void DesktopCapture::refresh()
{
    if (m_busy || !isEnabled() || !m_window || !m_window->isVisible() || !supported())
        return;
    m_busy = true;
    lgcapture::grabScreen(m_window, this, [this](const QImage &screen) {
        m_busy = false;
        adopt(screen);
    });
}

void DesktopCapture::adopt(const QImage &screen)
{
    if (screen.isNull())
        return;
    const bool wasReady = ready();
    m_pending = screen;
    m_frameSize = screen.size();
    update();   // one frame: the shared blur and every glass surface follow the new texture
    if (!wasReady)
        emit readyChanged();
}

QSGNode *DesktopCapture::updatePaintNode(QSGNode *old, UpdatePaintNodeData *)
{
    auto *node = static_cast<CaptureNode *>(old);
    const QRect place = m_window ? lgcapture::placement(m_window) : QRect();
    if (!ready()) {
        delete node;
        return nullptr;
    }
    if (place.isNull() || !m_window->screen())
        return node;   // position not known yet: keep what is drawn and its texture
    if (!node)
        node = new CaptureNode;
    if (!m_pending.isNull()) {
        node->setTexture(window()->createTextureFromImage(m_pending));
        m_pending = QImage();   // the GPU holds it now: no second copy in RAM
    }
    const qreal scale = m_frameSize.width() / qreal(m_window->screen()->geometry().width());
    const QPointF origin = place.topLeft() + mapToScene(QPointF(0, 0));
    node->setShape(boundingRect(), m_radius, QRectF(origin * scale, size() * scale));
    return node;
}
