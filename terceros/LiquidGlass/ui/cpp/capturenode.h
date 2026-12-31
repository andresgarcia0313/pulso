#pragma once

#include <QSGGeometryNode>
#include <QSGTextureMaterial>

#include <memory>

// The captured screen drawn as a rounded rectangle: one triangle fan, so the corners cost no mask,
// no extra pass and no offscreen texture.
class CaptureNode : public QSGGeometryNode
{
public:
    CaptureNode();

    void setTexture(QSGTexture *texture);   // takes ownership
    bool hasTexture() const { return bool(m_texture); }
    // `source` is the part of the texture to show, in its pixels.
    void setShape(const QRectF &rect, qreal radius, const QRectF &source);

private:
    QSGGeometry m_geometry;
    QSGTextureMaterial m_material;
    std::unique_ptr<QSGTexture> m_texture;
};
