#include "IconButtonShapes.h"

namespace md3e {

IconButtonShapes::IconButtonShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &IconButtonShapes::refresh);
    refresh();
}

void IconButtonShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("shapes.full")))
        emit shapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(Appearance::token("shapes.full")))
        emit pressedShapeChanged();
}

void IconButtonShapes::setShape(QVariant value)
{
    if (!m_shape.assign(value))
        return;
    emit shapeChanged();
}

void IconButtonShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(value))
        return;
    emit pressedShapeChanged();
}

IconButtonShapes *IconButtonShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new IconButtonShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
