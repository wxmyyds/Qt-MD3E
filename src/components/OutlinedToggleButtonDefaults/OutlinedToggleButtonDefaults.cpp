#include "OutlinedToggleButtonDefaults.h"

namespace md3e {

ToggleButtonColors * OutlinedToggleButtonDefaults::colors(const QVariantMap &overrides) const
{
    auto *value = new ToggleButtonColors(ToggleButtonColors::Variant::Outlined);
    style::apply(value, overrides);
    return value;
}

QVariant OutlinedToggleButtonDefaults::border(bool enabled, bool checked, qreal height) const
{
    if (checked) return QVariant::fromValue(nullptr);
    return ButtonDefaults::instance()->outlinedButtonBorder(enabled, height < 0 ? size() : height);
}

QVariantMap OutlinedToggleButtonDefaults::contentPaddingFor(qreal height, bool start, bool end) const
{
    return ButtonDefaults::instance()->contentPaddingFor(height < 0 ? size() : height, start, end);
}

ToggleButtonShapes * OutlinedToggleButtonDefaults::shapesFor(qreal height) const
{
    return ToggleButtonDefaults::instance()->shapesFor(height);
}

ToggleButtonShapes * OutlinedToggleButtonDefaults::squareShapesFor(qreal height) const
{
    return ToggleButtonDefaults::instance()->squareShapesFor(height);
}

} // namespace md3e
