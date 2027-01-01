#include "FilledTonalToggleButtonDefaults.h"

namespace md3e {

ToggleButtonColors * FilledTonalToggleButtonDefaults::colors(const QVariantMap &overrides) const
{
    auto *value = new ToggleButtonColors(ToggleButtonColors::Variant::Tonal);
    style::apply(value, overrides);
    return value;
}

ToggleButtonElevation * FilledTonalToggleButtonDefaults::elevation(const QVariantMap &overrides) const
{
    return style::make<ToggleButtonElevation>(overrides);
}

QVariantMap FilledTonalToggleButtonDefaults::contentPaddingFor(qreal height, bool start, bool end) const
{
    return ButtonDefaults::instance()->contentPaddingFor(height < 0 ? size() : height, start, end);
}

ToggleButtonShapes * FilledTonalToggleButtonDefaults::shapesFor(qreal height) const
{
    return ToggleButtonDefaults::instance()->shapesFor(height);
}

ToggleButtonShapes * FilledTonalToggleButtonDefaults::squareShapesFor(qreal height) const
{
    return ToggleButtonDefaults::instance()->squareShapesFor(height);
}

} // namespace md3e
