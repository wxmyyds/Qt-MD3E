#include "ButtonShapes.h"

namespace md3e {

ButtonShapes::ButtonShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ButtonShapes::refresh);
    refresh();
}

void ButtonShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("shapes.full")))
        emit shapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(Appearance::token("button.sizes.small.pressed")))
        emit pressedShapeChanged();
}

void ButtonShapes::setShape(QVariant value)
{
    if (!m_shape.assign(this, value, &ButtonShapes::shapeChanged))
        return;
    emit shapeChanged();
}

void ButtonShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(this, value, &ButtonShapes::pressedShapeChanged))
        return;
    emit pressedShapeChanged();
}

ButtonShapes *ButtonShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new ButtonShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
