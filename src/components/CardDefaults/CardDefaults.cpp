#include "CardDefaults.h"

namespace md3e {

CardColors * CardDefaults::cardColors(const QVariantMap &overrides) const
{
    auto *value = new CardColors(CardColors::Variant::Filled);
    style::apply(value, overrides);
    return value;
}

CardElevation * CardDefaults::cardElevation(const QVariantMap &overrides) const
{
    auto *value = new CardElevation;
    value->setDefaultElevation(0);
    value->setPressedElevation(0);
    value->setFocusedElevation(0);
    value->setHoveredElevation(1);
    value->setDraggedElevation(6);
    value->setDisabledElevation(0);
    style::apply(value, overrides);
    return value;
}

CardColors * CardDefaults::elevatedCardColors(const QVariantMap &overrides) const
{
    auto *value = new CardColors(CardColors::Variant::Elevated);
    style::apply(value, overrides);
    return value;
}

CardElevation * CardDefaults::elevatedCardElevation(const QVariantMap &overrides) const
{
    auto *value = new CardElevation;
    value->setDefaultElevation(1);
    value->setPressedElevation(1);
    value->setFocusedElevation(1);
    value->setHoveredElevation(3);
    value->setDraggedElevation(8);
    value->setDisabledElevation(1);
    style::apply(value, overrides);
    return value;
}

CardColors * CardDefaults::outlinedCardColors(const QVariantMap &overrides) const
{
    auto *value = new CardColors(CardColors::Variant::Outlined);
    style::apply(value, overrides);
    return value;
}

CardElevation * CardDefaults::outlinedCardElevation(const QVariantMap &overrides) const
{
    auto *value = new CardElevation;
    value->setDefaultElevation(0);
    value->setPressedElevation(0);
    value->setFocusedElevation(0);
    value->setHoveredElevation(0);
    value->setDraggedElevation(6);
    value->setDisabledElevation(0);
    style::apply(value, overrides);
    return value;
}

QVariantMap CardDefaults::outlinedCardBorder(bool enabled) const
{
    const auto *colors = ThemeController::instance()->colors();
    const auto disabled = style::tint(colors->surfaceContainerLow(), ColorPalette::applyAlpha(
        colors->outline(), Appearance::token("card.disabledOutlineOpacity").toReal()));
    return stroke(Appearance::token("card.outlineWidth").toReal(), enabled ? colors->outlineVariant() : disabled);
}

} // namespace md3e
