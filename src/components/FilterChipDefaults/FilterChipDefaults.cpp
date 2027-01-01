#include "FilterChipDefaults.h"

namespace md3e {

QVariantMap ChipDefaults::arrangement(const QVariant &first, bool leading, bool trailing)
{
    if (first.typeId() != QMetaType::Bool && first.canConvert<double>())
        return {{"leadingSpacing", first}, {"trailingSpacing", first}};
    const auto normal = Appearance::token("chip.horizontalSpacing");
    const auto compact = Appearance::token("chip.compactHorizontalSpacing");
    return {{"leadingSpacing", first.toBool() || leading ? compact : normal},
            {"trailingSpacing", trailing ? compact : normal}};
}

QVariantMap ChipDefaults::insets(bool input, bool avatar, bool leading, bool trailing)
{
    const auto icon = Appearance::token("chip.iconPadding").toReal();
    const auto empty = input ? Appearance::token("chip.avatarPadding").toReal() : icon;
    return padding(avatar || !leading ? empty : icon, 0, trailing ? icon : empty, 0);
}

QVariantMap ChipDefaults::border(bool enabled, bool selected, QColor normal, QColor active, QColor disabled,
                                 QColor disabledActive, QVariant width, qreal selectedWidth)
{
    const auto *palette = ThemeController::instance()->colors();
    if (selected) {
        const auto color = enabled ? active : disabledActive;
        return stroke(selectedWidth, color.isValid() ? color : QColor(Qt::transparent));
    }
    if (!disabled.isValid())
        disabled = ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("chip.disabledContainerOpacity").toReal());
    if (!normal.isValid())
        normal = palette->outlineVariant();
    return stroke(width.isValid() ? width.toReal() : Appearance::token("chip.outlineWidth").toReal(),
                  enabled ? normal : disabled);
}

SelectableChipColors *FilterChipDefaults::elevatedFilterChipColors(const QVariantMap &overrides) const
{
    auto *value = new SelectableChipColors(SelectableChipColors::Variant::Elevated);
    style::apply(value, overrides);
    return value;
}

SelectableChipElevation *FilterChipDefaults::filterChipElevation(const QVariantMap &overrides) const
{
    auto *value = new SelectableChipElevation(SelectableChipElevation::Variant::Filter);
    style::apply(value, overrides);
    return value;
}

SelectableChipElevation *FilterChipDefaults::elevatedFilterChipElevation(const QVariantMap &overrides) const
{
    auto *value = new SelectableChipElevation(SelectableChipElevation::Variant::Elevated);
    style::apply(value, overrides);
    return value;
}

} // namespace md3e
