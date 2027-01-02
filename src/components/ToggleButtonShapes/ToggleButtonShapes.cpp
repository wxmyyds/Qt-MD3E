#include "ToggleButtonShapes.h"

namespace md3e {

ToggleButtonShapes::ToggleButtonShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ToggleButtonShapes::refresh);
    refresh();
}

void ToggleButtonShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("shapes.full")))
        emit shapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(Appearance::token("button.sizes.small.pressed")))
        emit pressedShapeChanged();
    if (m_checkedShape.followsTheme() && m_checkedShape.update(Appearance::token("button.sizes.small.square")))
        emit checkedShapeChanged();
}

void ToggleButtonShapes::setShape(QVariant value)
{
    if (!m_shape.assign(this, value, &ToggleButtonShapes::shapeChanged))
        return;
    emit shapeChanged();
}

void ToggleButtonShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(this, value, &ToggleButtonShapes::pressedShapeChanged))
        return;
    emit pressedShapeChanged();
}

void ToggleButtonShapes::setCheckedShape(QVariant value)
{
    if (!m_checkedShape.assign(this, value, &ToggleButtonShapes::checkedShapeChanged))
        return;
    emit checkedShapeChanged();
}

ToggleButtonShapes *ToggleButtonShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new ToggleButtonShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
