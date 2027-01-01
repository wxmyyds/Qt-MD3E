#include "IconToggleButtonShapes.h"

namespace md3e {

IconToggleButtonShapes::IconToggleButtonShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &IconToggleButtonShapes::refresh);
    refresh();
}

void IconToggleButtonShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("shapes.full")))
        emit shapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(Appearance::token("shapes.full")))
        emit pressedShapeChanged();
    if (m_checkedShape.followsTheme() && m_checkedShape.update(Appearance::token("shapes.full")))
        emit checkedShapeChanged();
}

void IconToggleButtonShapes::setShape(QVariant value)
{
    if (!m_shape.assign(value))
        return;
    emit shapeChanged();
}

void IconToggleButtonShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(value))
        return;
    emit pressedShapeChanged();
}

void IconToggleButtonShapes::setCheckedShape(QVariant value)
{
    if (!m_checkedShape.assign(value))
        return;
    emit checkedShapeChanged();
}

IconToggleButtonShapes *IconToggleButtonShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new IconToggleButtonShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
