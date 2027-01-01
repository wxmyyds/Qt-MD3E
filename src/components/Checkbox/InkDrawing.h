#pragma once

#include <QQuickPaintedItem>
#include <QVariantAnimation>
#include <array>

namespace md3e {

// Motion tracks retain their live value on reversal and never restart for
// an unrelated color, token or interaction notification.
class InkMotion : public QVariantAnimation {
  public:
    void move(const QVariant &target, bool animate, QObject *spec);
    void move(const QVariant &target, bool animate, int duration, const QVariantList &curve,
              QEasingCurve::Type type = QEasingCurve::BezierSpline);
};

class InkBorder final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QColor color READ color NOTIFY changed)
    Q_PROPERTY(qreal width READ width NOTIFY changed)
  public:
    QColor color() const { return m_color; }
    qreal width() const { return m_width; }
    void set(qreal width, const QColor &color);
  signals:
    void changed();
  private:
    qreal m_width = 0;
    QColor m_color = Qt::transparent;
};

class InkRect : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
    Q_PROPERTY(InkBorder *border READ border CONSTANT)
    Q_PROPERTY(qreal radius READ radius NOTIFY cornersChanged)
    Q_PROPERTY(qreal topLeftRadius READ topLeftRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal topRightRadius READ topRightRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal bottomRightRadius READ bottomRightRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal bottomLeftRadius READ bottomLeftRadius NOTIFY cornersChanged)
  public:
    using Corners = std::array<qreal, 4>;
    InkRect(QQuickItem *parent, const QString &name);
    void paint(QPainter *painter) override;
    InkBorder *border() { return &m_border; }
    QColor color() const { return m_color; }
    void setColor(const QColor &color);
    void setRadius(qreal value) { setCorners({value, value, value, value}); }
    void setCorners(const Corners &corners);
    const Corners &corners() const { return m_corners; }
    qreal radius() const { return *std::max_element(m_corners.begin(), m_corners.end()); }
    qreal topLeftRadius() const { return m_corners[0]; }
    qreal topRightRadius() const { return m_corners[1]; }
    qreal bottomRightRadius() const { return m_corners[2]; }
    qreal bottomLeftRadius() const { return m_corners[3]; }
    void focusFrame(QQuickItem *target, qreal offset, qreal thickness, qreal radius, const QColor &color);
  signals:
    void colorChanged();
    void cornersChanged();
  private:
    QColor m_color = Qt::transparent;
    InkBorder m_border;
    Corners m_corners{};
};

} // namespace md3e
