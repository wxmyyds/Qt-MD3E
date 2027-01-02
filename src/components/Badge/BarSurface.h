#pragma once

#include <QPainter>
#include <QQuickPaintedItem>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class BarSurface : public QQuickPaintedItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged FINAL)
    Q_PROPERTY(qreal radius READ radius NOTIFY radiusChanged FINAL)

  public:
    explicit BarSurface(QQuickItem *parent) : QQuickPaintedItem(parent) {}
    QColor color() const { return m_color; }
    qreal radius() const { return m_radius; }
    void setColor(const QColor &value)
    {
        if (m_color == value)
            return;
        m_color = value;
        update();
        emit colorChanged();
    }
    void setRadius(qreal value)
    {
        if (m_radius == value)
            return;
        m_radius = value;
        setAntialiasing(value > 0);
        update();
        emit radiusChanged();
    }
    void paint(QPainter *painter) override
    {
        if (m_radius <= 0) {
            painter->fillRect(boundingRect(), m_color);
            return;
        }
        painter->setRenderHint(QPainter::Antialiasing);
        painter->setPen(Qt::NoPen);
        painter->setBrush(m_color);
        painter->drawRoundedRect(boundingRect(), m_radius, m_radius);
    }

  protected:
    void geometryChange(const QRectF &rect, const QRectF &old) override
    {
        QQuickPaintedItem::geometryChange(rect, old);
        // A shrinking bar may occupy a fraction of a logical pixel, which
        // would round to a null image on the software scene graph.
        const auto size = rect.size();
        if (!size.isEmpty() && (size.width() < 1 || size.height() < 1))
            setTextureSize({qCeil(size.width()), qCeil(size.height())});
        else if (!textureSize().isEmpty())
            setTextureSize({});
    }

  signals:
    void colorChanged();
    void radiusChanged();

  private:
    QColor m_color;
    qreal m_radius = 0;
};

} // namespace md3e
