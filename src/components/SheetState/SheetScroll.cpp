#include "SheetScroll.h"

namespace md3e {

SheetScroll::SheetScroll(QQuickItem *parent) : QQuickItem(parent), m_body(new ComponentSlot(this))
{
    setClip(true);
    connect(m_body, &ComponentSlot::itemChanged, this, &SheetScroll::contentHeightChanged);
    connect(m_body, &QQuickItem::implicitHeightChanged, this, &SheetScroll::contentHeightChanged);
    connect(this, &QQuickItem::heightChanged, this, [this] { moveTo(contentY()); });
    connect(&m_inertia, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { moveTo(v.toReal()); });
}

qreal SheetScroll::contentHeight() const
{
    return m_body->item() ? m_body->item()->height() : 0;
}

void SheetScroll::configure(QQmlComponent *content, QColor ink, qreal width, qreal padding)
{
    setWidth(width);
    m_body->setX(padding);
    m_body->setWidth(qMax<qreal>(0, width - 2 * padding));
    m_body->setContentColor(ink);
    m_body->setSource(content);
    if (auto *item = m_body->item()) {
        item->setWidth(m_body->width());
        if (item->inherits("QQuickText") && item->property("color").value<QColor>() != ink)
            item->setProperty("color", ink);
    }
    moveTo(contentY());
}

void SheetScroll::moveTo(qreal y)
{
    y = qBound<qreal>(0, y, qMax<qreal>(0, contentHeight() - height()));
    if (contentY() == y) return;
    m_body->setY(-y);
    emit contentYChanged();
}

bool SheetScroll::containsItem(QQuickItem *item) const
{
    return item && m_body->isAncestorOf(item);
}

void SheetScroll::reveal(QQuickItem *item)
{
    if (!containsItem(item)) return;
    const qreal top = item->mapToItem(m_body, QPointF()).y();
    if (top < contentY()) moveTo(top);
    else if (top + item->height() > contentY() + height()) moveTo(top + item->height() - height());
}

void SheetScroll::cancelFlick() { m_inertia.stop(); }

void SheetScroll::flick(qreal velocity)
{
    cancelFlick();
    if (qAbs(velocity) < 50 || height() >= contentHeight()) return;
    const qreal speed = qBound<qreal>(-2500, velocity, 2500);
    const qreal seconds = qAbs(speed) / 2500;
    m_inertia.setDuration(qRound(seconds * 1000));
    m_inertia.setStartValue(contentY());
    m_inertia.setEndValue(contentY() + speed * seconds / 2);
    m_inertia.setEasingCurve(QEasingCurve::OutQuad);
    m_inertia.start();
}

} // namespace md3e
