#include "ChipShapes.h"

namespace md3e {

ChipShapes::ChipShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ChipShapes::refresh);
    refresh();
}

void ChipShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("chip.radius")))
        emit shapeChanged();
    if (m_selectedShape.followsTheme() && m_selectedShape.update(Appearance::token("shapes.full")))
        emit selectedShapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(Appearance::token("chip.pressedRadius")))
        emit pressedShapeChanged();
}

void ChipShapes::setShape(QVariant value)
{
    if (!m_shape.assign(this, value, &ChipShapes::shapeChanged))
        return;
    emit shapeChanged();
}

void ChipShapes::setSelectedShape(QVariant value)
{
    if (!m_selectedShape.assign(this, value, &ChipShapes::selectedShapeChanged))
        return;
    emit selectedShapeChanged();
}

void ChipShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(this, value, &ChipShapes::pressedShapeChanged))
        return;
    emit pressedShapeChanged();
}

QVariant ChipShapes::resolve(bool selected, bool pressed) const
{
    if (pressed) return pressedShape();
    if (selected) return selectedShape();
    return shape();
}

ChipShapes *ChipShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new ChipShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
