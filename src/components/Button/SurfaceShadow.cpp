#include "SurfaceShadow.h"

#include "Appearance.h"
#include "ButtonDrawing.h"
#include "ButtonSurface.h"

#include <QPainter>
#include <QQuickWindow>

#include <algorithm>

namespace md3e {

// Cache the unmodulated key and ambient shadows. Hovering from 0 to 1 only
// changes opacity; a new mask is needed for an actual shape or blur change.
class ShadowContext final : public QObject {
  public:
    using QObject::QObject;

    void render(QPainter *painter, const QPainterPath &path, const QSize &pixels, qreal dpr,
                const QColor &color, qreal blur, qreal opacity)
    {
        if (m_path != path || m_pixels != pixels || m_dpr != dpr || m_color != color || m_blur != blur) {
            m_path = path;
            m_pixels = pixels;
            m_dpr = dpr;
            m_color = color;
            m_blur = blur;
            QImage mask(pixels, QImage::Format_Alpha8);
            if (mask.isNull())
                return;
            mask.fill(0);
            mask.setDevicePixelRatio(dpr);
            QPainter source(&mask);
            source.setRenderHint(QPainter::Antialiasing);
            source.fillPath(path, Qt::black);
            source.end();
            m_ambient = blurred(mask, blur * dpr);
            m_key = blurred(mask, blur * dpr / 2);
        }
        painter->setOpacity(opacity * 0.15);
        painter->drawImage(QPointF(), m_ambient);
        painter->setOpacity(opacity * 0.30);
        painter->drawImage(QPointF(), m_key);
    }

  private:
    QImage blurred(const QImage &mask, qreal radius) const
    {
        const int w = mask.width(), h = mask.height();
        QImage image(mask.size(), QImage::Format_ARGB32_Premultiplied);
        if (image.isNull()) return {};
        image.setDevicePixelRatio(m_dpr);
        // Canvas shadowBlur uses three box passes with radius round(blur / 2).
        // Accumulate separably, rounding only once per pass. Sliding sums keep
        // the cost per pixel independent of the elevation and device scale.
        const int r = qMax(1, qRound(radius / 2));
        const int area = (2 * r + 1) * (2 * r + 1);
        QImage alpha = mask.copy();
        if (alpha.isNull()) return {};
        QList<int> columns(w);
        QList<int> rows(w * h);
        for (int pass = 0; pass < 3; ++pass) {
            for (int y = 0; y < h; ++y) {
                const auto *source = alpha.constScanLine(y);
                auto *row = rows.data() + y * w;
                int sum = 0;
                for (int x = -r; x < w; ++x) {
                    if (x + r < w) sum += source[x + r];
                    if (x > r) sum -= source[x - r - 1];
                    if (x >= 0) row[x] = sum;
                }
            }
            columns.fill(0);
            for (int y = -r; y < h; ++y) {
                const int *add = y + r < h ? rows.constData() + (y + r) * w : nullptr;
                const int *remove = y > r ? rows.constData() + (y - r - 1) * w : nullptr;
                auto *line = y >= 0 ? alpha.scanLine(y) : nullptr;
                for (int x = 0; x < w; ++x) {
                    if (add) columns[x] += add[x];
                    if (remove) columns[x] -= remove[x];
                    if (line) line[x] = uchar((columns[x] + area / 2) / area);
                }
            }
        }
        for (int y = 0; y < h; ++y) {
            auto *dst = reinterpret_cast<QRgb *>(image.scanLine(y));
            const auto *src = alpha.constScanLine(y);
            for (int x = 0; x < w; ++x)
                dst[x] = qPremultiply(qRgba(m_color.red(), m_color.green(), m_color.blue(),
                                           qRound(src[x] * m_color.alphaF())));
        }
        return image;
    }

    QImage m_ambient, m_key;
    QPainterPath m_path;
    QSize m_pixels;
    qreal m_dpr = 0;
    QColor m_color;
    qreal m_blur = 0;
};

SurfaceShadow::SurfaceShadow(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    setZ(-1);
    setVisible(false);
    connect(parent, &QQuickItem::widthChanged, this, &SurfaceShadow::resizeToParent);
    connect(parent, &QQuickItem::heightChanged, this, &SurfaceShadow::resizeToParent);
    if (auto *surface = qobject_cast<ButtonSurface *>(parent)) {
        setCorners(surface->corners());
        connect(surface, &ButtonSurface::cornersChanged, this, [this, surface] { setCorners(surface->corners()); });
    }
    connect(this, &QQuickItem::visibleChanged, this, &SurfaceShadow::ensureContext);
    connect(this, &QQuickItem::enabledChanged, this, [this] {
        if (!isEnabled())
            snap();
    });
    connect(&m_animation, &QVariantAnimation::valueChanged, this,
            [this](const QVariant &value) { applyElevation(value.toReal()); });
    resizeToParent();
}

QObject *SurfaceShadow::context() const { return m_context; }

void SurfaceShadow::ensureContext()
{
    if (isVisible() && !m_context) {
        m_context = new ShadowContext(this);
        emit contextChanged();
    }
    if (isVisible())
        update();
}

void SurfaceShadow::setTint(const QColor &color)
{
    if (m_tint == color)
        return;
    m_tint = color;
    if (isVisible())
        update();
    emit tintChanged();
}

void SurfaceShadow::setCorners(const std::array<qreal, 4> &corners)
{
    if (m_corners == corners)
        return;
    m_corners = corners;
    if (isVisible())
        update();
    emit cornersChanged();
}

void SurfaceShadow::setSnapWhenDisabled(bool value)
{
    if (m_snap == value)
        return;
    m_snap = value;
    if (m_snap)
        snap();
    emit snapWhenDisabledChanged();
}

void SurfaceShadow::snap()
{
    m_animation.stop();
    applyElevation(m_target);
}

void SurfaceShadow::setTargetElevation(qreal value)
{
    if (m_target == value)
        return;
    m_animation.stop();
    m_target = value;
    auto *surface = qobject_cast<ButtonSurface *>(parentItem());
    auto *motion = Appearance::token("animation.expressiveFastEffects").value<QObject *>();
    if (m_snap || !isEnabled() || !window() || !motion || (surface && !surface->isReady()))
        applyElevation(value);
    else if (value != m_elevation)
        button::animate(m_animation, motion, m_elevation, value);
    emit targetElevationChanged();
}

void SurfaceShadow::applyElevation(qreal value)
{
    if (m_elevation == value)
        return;
    m_elevation = value;
    resizeToParent();
    setVisible(value > 0.01);
    if (isVisible())
        update();
    emit elevationChanged();
}

void SurfaceShadow::resizeToParent()
{
    if (!parentItem())
        return;
    const qreal margin = bleed();
    setPosition({-margin, -margin});
    setSize(parentItem()->size() + QSizeF(2 * margin, 2 * margin));
}

void SurfaceShadow::paint(QPainter *painter)
{
    if (!m_context || m_elevation <= 0.01 || !m_tint.alpha())
        return;
    const qreal margin = bleed();
    const QRectF rect = boundingRect().adjusted(margin, margin, -margin, -margin);
    if (rect.isEmpty())
        return;
    const qreal dpr = window()->effectiveDevicePixelRatio();
    const auto path = button::outline(rect.translated(0, offsetY()), m_corners);
    m_context->render(painter, path, (size() * dpr).toSize(), dpr, m_tint, blur(), qMin<qreal>(1, m_elevation));
}

} // namespace md3e
