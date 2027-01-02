#include "ListItemShapes.h"
#include "../Button/ButtonStyle.h"

namespace md3e {

ListItemShapes::ListItemShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ListItemShapes::refresh);
    refresh();
}

void ListItemShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("list.innerRadius")))
        emit shapeChanged();
    if (m_selectedShape.followsTheme() && m_selectedShape.update(Appearance::token("list.outerRadius")))
        emit selectedShapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(Appearance::token("list.outerRadius")))
        emit pressedShapeChanged();
    if (m_focusedShape.followsTheme() && m_focusedShape.update(Appearance::token("list.outerRadius")))
        emit focusedShapeChanged();
    if (m_hoveredShape.followsTheme() && m_hoveredShape.update(Appearance::token("list.hoverRadius")))
        emit hoveredShapeChanged();
    if (m_draggedShape.followsTheme() && m_draggedShape.update(Appearance::token("list.outerRadius")))
        emit draggedShapeChanged();
}

void ListItemShapes::setShape(QVariant value)
{
    if (!m_shape.assign(this, button::value(value), &ListItemShapes::shapeChanged))
        return;
    emit shapeChanged();
}

void ListItemShapes::setSelectedShape(QVariant value)
{
    if (!m_selectedShape.assign(this, button::value(value), &ListItemShapes::selectedShapeChanged))
        return;
    emit selectedShapeChanged();
}

void ListItemShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(this, button::value(value), &ListItemShapes::pressedShapeChanged))
        return;
    emit pressedShapeChanged();
}

void ListItemShapes::setFocusedShape(QVariant value)
{
    if (!m_focusedShape.assign(this, button::value(value), &ListItemShapes::focusedShapeChanged))
        return;
    emit focusedShapeChanged();
}

void ListItemShapes::setHoveredShape(QVariant value)
{
    if (!m_hoveredShape.assign(this, button::value(value), &ListItemShapes::hoveredShapeChanged))
        return;
    emit hoveredShapeChanged();
}

void ListItemShapes::setDraggedShape(QVariant value)
{
    if (!m_draggedShape.assign(this, button::value(value), &ListItemShapes::draggedShapeChanged))
        return;
    emit draggedShapeChanged();
}

QVariant ListItemShapes::resolve(bool interactive, bool enabled, bool selected, bool hovered, bool focused, bool pressed, bool dragged) const
{
    if (!enabled) return selected ? selectedShape() : shape();
    if (!interactive) return shape();
    if (pressed) return pressedShape();
    if (dragged) return draggedShape();
    if (selected) return selectedShape();
    if (focused) return focusedShape();
    if (hovered) return hoveredShape();
    return shape();
}

ListItemShapes *ListItemShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new ListItemShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
