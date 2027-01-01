#include "MenuItemShapes.h"

namespace md3e {

MenuItemShapes::MenuItemShapes(QObject *parent) : QObject(parent)
{
}

void MenuItemShapes::setShape(QVariant value)
{
    if (!m_shape.assign(value))
        return;
    emit shapeChanged();
}

void MenuItemShapes::setSelectedShape(QVariant value)
{
    if (!m_selectedShape.assign(value))
        return;
    emit selectedShapeChanged();
}

MenuItemShapes *MenuItemShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new MenuItemShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
