#include "InkDrawing.h"
#include "../Button/ButtonDrawing.h"

#include <QPainter>

namespace md3e {

void InkMotion::move(const QVariant &target, bool animate, QObject *spec)
{
    const bool spatial = spec && spec->property("curve").isValid();
    move(target, animate, spec ? spec->property("duration").toInt() : 0,
         spec ? spec->property(spatial ? "curve" : "bezierCurve").toList() : QVariantList(),
         !spec || spatial ? QEasingCurve::BezierSpline : QEasingCurve::Type(spec->property("type").toInt()));
}

void InkMotion::move(const QVariant &target, bool animate, int duration, const QVariantList &points,
                     QEasingCurve::Type type)
{
    if (endValue() == target && (animate || state() == Stopped))
        return;
    const QVariant from = currentValue();
    stop();
    const bool run = animate && duration > 0 && from.isValid() && from != target;
    {
        QSignalBlocker block(this);
        setDuration(qMax(0, duration));
        QEasingCurve curve(type);
        if (type == QEasingCurve::BezierSpline) {
            for (qsizetype i = 0; i + 5 < points.size(); i += 6)
                curve.addCubicBezierSegment({points[i].toReal(), points[i + 1].toReal()},
                                            {points[i + 2].toReal(), points[i + 3].toReal()},
                                            {points[i + 4].toReal(), points[i + 5].toReal()});
        }
        setEasingCurve(curve);
        setStartValue(run ? from : target);
        setEndValue(target);
        setCurrentTime(0);
    }
    if (run)
        start();
    else if (target != from)
        emit valueChanged(target);
}

void InkBorder::set(qreal width, const QColor &color)
{
    if (m_width == width && m_color == color)
        return;
    m_width = width;
    m_color = color;
    emit changed();
}

InkRect::InkRect(QQuickItem *parent, const QString &name) : QQuickPaintedItem(parent)
{
    setObjectName(name);
    setAntialiasing(true);
    m_border.setParent(this);
    connect(&m_border, &InkBorder::changed, this, [this] { update(); });
}

void InkRect::setColor(const QColor &value)
{
    if (m_color == value)
        return;
    m_color = value;
    update();
    emit colorChanged();
}

void InkRect::setCorners(const Corners &value)
{
    if (m_corners == value)
        return;
    m_corners = value;
    update();
    emit cornersChanged();
}

void InkRect::focusFrame(QQuickItem *target, qreal offset, qreal thickness, qreal radius, const QColor &color)
{
    const qreal margin = offset + thickness;
    setSize(target->size() + QSizeF(2 * margin, 2 * margin));
    setPosition((parentItem() == target ? QPointF() : target->position()) - QPointF(margin, margin));
    setRadius(radius + margin);
    m_border.set(thickness, color);
}

void InkRect::paint(QPainter *painter)
{
    painter->setRenderHint(QPainter::Antialiasing);
    const QRectF rect = boundingRect();
    const auto outer = button::outline(rect, m_corners);
    const qreal stroke = qMax<qreal>(0, m_border.width());
    if (stroke > 0 && m_border.color().alpha()) {
        const auto inner = button::outline(rect.adjusted(stroke, stroke, -stroke, -stroke), m_corners, -stroke);
        QPainterPath outline = outer;
        outline.addPath(inner);
        painter->fillPath(outline, m_border.color());
        if (m_color.alpha())
            painter->fillPath(inner, m_color);
    } else if (m_color.alpha()) {
        painter->fillPath(outer, m_color);
    }
}

} // namespace md3e
