#include "MenuGroupShapes.h"

namespace md3e {

MenuGroupShapes::MenuGroupShapes(QObject *parent) : QObject(parent)
{
}

void MenuGroupShapes::setShape(QVariant value)
{
    if (!m_shape.assign(this, value, &MenuGroupShapes::shapeChanged))
        return;
    emit shapeChanged();
}

void MenuGroupShapes::setInactiveShape(QVariant value)
{
    if (!m_inactiveShape.assign(this, value, &MenuGroupShapes::inactiveShapeChanged))
        return;
    emit inactiveShapeChanged();
}

MenuGroupShapes *MenuGroupShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new MenuGroupShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
