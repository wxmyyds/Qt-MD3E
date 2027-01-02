#include "BottomSheetDragHandle.h"
#include "Appearance.h"
#include "ColorPalette.h"

#include <QPainter>
#include <QQmlContext>
#include <QQmlProperty>

namespace md3e {

BottomSheetDragHandle::BottomSheetDragHandle(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &BottomSheetDragHandle::refresh);
    connect(this, &QQuickItem::heightChanged, this, [this] {
        if (!m_shape)
            emit shapeChanged();
    });
    connect(this, &BottomSheetDragHandle::shapeChanged, this, [this] {
        if (!m_radius)
            emit radiusChanged();
    });
    connect(this, &BottomSheetDragHandle::radiusChanged, this, [this] { update(); });
    refresh();
}

void BottomSheetDragHandle::componentComplete()
{
    QQuickPaintedItem::componentComplete();
    QQmlProperty::write(this, "Accessible.ignored", true, qmlContext(this));
}

void BottomSheetDragHandle::refresh()
{
    setImplicitSize(Appearance::token("bottomSheet.handleWidth").toReal(),
                    Appearance::token("bottomSheet.handleHeight").toReal());
    if (!m_explicitColor) {
        const auto next = ColorPalette::applyAlpha(Appearance::token("bottomSheet.handleColor").value<QColor>(), 0.4);
        if (m_color != next) {
            m_color = next;
            emit colorChanged();
            update();
        }
    }
}

void BottomSheetDragHandle::setShape(qreal value)
{
    const auto previous = shape();
    m_shape = value;
    if (value != previous)
        emit shapeChanged();
}

void BottomSheetDragHandle::setRadius(qreal value)
{
    const auto previous = radius();
    m_radius = value;
    if (value != previous)
        emit radiusChanged();
}

void BottomSheetDragHandle::setColor(const QColor &value)
{
    m_explicitColor = true;
    if (m_color == value)
        return;
    m_color = value;
    emit colorChanged();
    update();
}

void BottomSheetDragHandle::paint(QPainter *painter)
{
    painter->setPen(Qt::NoPen);
    painter->setBrush(m_color);
    painter->drawRoundedRect(boundingRect(), radius(), radius());
}

} // namespace md3e
