#include "capturenode.h"

#include <QtMath>

namespace {
constexpr int kArcSegments = 8;   // per corner: smooth at window radii, 38 vertices in all
}

CaptureNode::CaptureNode() : m_geometry(QSGGeometry::defaultAttributes_TexturedPoint2D(), 0)
{
    m_geometry.setDrawingMode(QSGGeometry::DrawTriangleFan);
    m_material.setFiltering(QSGTexture::Linear);
    setGeometry(&m_geometry);
    setMaterial(&m_material);
}

void CaptureNode::setTexture(QSGTexture *texture)
{
    m_material.setTexture(texture);
    m_texture.reset(texture);
    markDirty(DirtyMaterial);
}

void CaptureNode::setShape(const QRectF &rect, qreal radius, const QRectF &source)
{
    const QSizeF texture = m_texture ? QSizeF(m_texture->textureSize()) : QSizeF(1, 1);
    const qreal r = qBound(0.0, radius, qMin(rect.width(), rect.height()) / 2);
    const QPointF centers[4] = {{rect.right() - r, rect.bottom() - r}, {rect.left() + r, rect.bottom() - r},
                                {rect.left() + r, rect.top() + r}, {rect.right() - r, rect.top() + r}};
    m_geometry.allocate(2 + 4 * (kArcSegments + 1));
    auto *v = m_geometry.vertexDataAsTexturedPoint2D();
    auto put = [&](int i, QPointF p) {
        const QPointF t = source.topLeft() + QPointF((p.x() - rect.left()) / rect.width() * source.width(),
                                                     (p.y() - rect.top()) / rect.height() * source.height());
        v[i].set(float(p.x()), float(p.y()), float(t.x() / texture.width()), float(t.y() / texture.height()));
    };
    put(0, rect.center());
    int i = 1;
    for (int corner = 0; corner < 4; ++corner) {
        for (int s = 0; s <= kArcSegments; ++s) {
            const qreal a = M_PI_2 * (corner + qreal(s) / kArcSegments);
            put(i++, centers[corner] + QPointF(r * qCos(a), r * qSin(a)));
        }
    }
    v[i] = v[1];   // close the fan
    markDirty(DirtyGeometry);
}
