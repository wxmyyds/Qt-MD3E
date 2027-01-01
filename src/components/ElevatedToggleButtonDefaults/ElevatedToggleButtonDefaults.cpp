#include "ElevatedToggleButtonDefaults.h"

namespace md3e {

ToggleButtonColors * ElevatedToggleButtonDefaults::colors(const QVariantMap &overrides) const
{
    auto *value = new ToggleButtonColors(ToggleButtonColors::Variant::Elevated);
    style::apply(value, overrides);
    return value;
}

ToggleButtonElevation * ElevatedToggleButtonDefaults::elevation(const QVariantMap &overrides) const
{
    auto *value = new ToggleButtonElevation;
    value->setDefaultElevation(1);
    value->setPressedElevation(1);
    value->setFocusedElevation(1);
    value->setHoveredElevation(3);
    style::apply(value, overrides);
    return value;
}

QVariantMap ElevatedToggleButtonDefaults::contentPaddingFor(qreal height, bool start, bool end) const
{
    return ButtonDefaults::instance()->contentPaddingFor(height < 0 ? size() : height, start, end);
}

ToggleButtonShapes * ElevatedToggleButtonDefaults::shapesFor(qreal height) const
{
    return ToggleButtonDefaults::instance()->shapesFor(height);
}

ToggleButtonShapes * ElevatedToggleButtonDefaults::squareShapesFor(qreal height) const
{
    return ToggleButtonDefaults::instance()->squareShapesFor(height);
}

} // namespace md3e
