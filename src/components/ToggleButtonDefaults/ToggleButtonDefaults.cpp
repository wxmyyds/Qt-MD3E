#include "ToggleButtonDefaults.h"

namespace md3e {

ToggleButtonColors * ToggleButtonDefaults::colors(const QVariantMap &overrides) const
{
    auto *value = new ToggleButtonColors(ToggleButtonColors::Variant::Filled);
    style::apply(value, overrides);
    return value;
}

ToggleButtonElevation * ToggleButtonDefaults::elevation(const QVariantMap &overrides) const
{
    return style::make<ToggleButtonElevation>(overrides);
}

ToggleButtonShapes * ToggleButtonDefaults::shapes(const QVariantMap &overrides) const
{
    return style::make<ToggleButtonShapes>(overrides);
}

qreal ToggleButtonDefaults::iconSizeFor(qreal height) const
{
    return ButtonDefaults::instance()->iconSizeFor(height < 0 ? size() : height);
}

qreal ToggleButtonDefaults::iconSpacingFor(qreal height) const
{
    return ButtonDefaults::instance()->iconSpacingFor(height < 0 ? size() : height);
}

QObject * ToggleButtonDefaults::textStyleFor(qreal height) const
{
    return ButtonDefaults::instance()->textStyleFor(height < 0 ? size() : height);
}

QVariantMap ToggleButtonDefaults::contentPaddingFor(qreal height, bool start, bool end) const
{
    return ButtonDefaults::instance()->contentPaddingFor(height < 0 ? size() : height, start, end);
}

ToggleButtonShapes * ToggleButtonDefaults::shapesFor(qreal height) const
{
    const auto key = ButtonDefaults::instance()->_keyForHeight(height < 0 ? size() : height);
    const auto s = sizeTokens("button.sizes", key);
    return shapes({{QStringLiteral("shape"), Appearance::token("shapes.full")},
                   {QStringLiteral("pressedShape"), s.value(QStringLiteral("pressed"))},
                   {QStringLiteral("checkedShape"), s.value(QStringLiteral("square"))}});
}

ToggleButtonShapes * ToggleButtonDefaults::squareShapesFor(qreal height) const
{
    const auto key = ButtonDefaults::instance()->_keyForHeight(height < 0 ? size() : height);
    const auto s = sizeTokens("button.sizes", key);
    return shapes({{QStringLiteral("shape"), s.value(QStringLiteral("square"))},
                   {QStringLiteral("pressedShape"), s.value(QStringLiteral("pressed"))},
                   {QStringLiteral("checkedShape"), Appearance::token("shapes.full")}});
}

} // namespace md3e
