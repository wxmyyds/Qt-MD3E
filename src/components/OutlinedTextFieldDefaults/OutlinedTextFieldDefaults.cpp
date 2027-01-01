#include "OutlinedTextFieldDefaults.h"

namespace md3e {
namespace {

QVariantMap indicatorOverrides(QVariantMap values)
{
    for (const auto *state : {"focused", "unfocused", "disabled", "error"}) {
        const auto border = QString::fromLatin1(state) + QStringLiteral("BorderColor");
        if (!values.contains(border))
            continue;
        const auto indicator = QString::fromLatin1(state) + QStringLiteral("IndicatorColor");
        const auto color = values.take(border);
        if (!values.contains(indicator))
            values.insert(indicator, color);
    }
    return values;
}

} // namespace

OutlinedTextFieldDefaults::OutlinedTextFieldDefaults(QObject *parent) : FieldDefaults(parent)
{
    watch("outlinedShape", SIGNAL(shapeChanged()));
    watch("outlineWidth", SIGNAL(unfocusedBorderThicknessChanged()));
    watch("focusedOutlineWidth", SIGNAL(focusedBorderThicknessChanged()));
}

TextFieldColors *OutlinedTextFieldDefaults::colors(const QVariantMap &overrides) const
{
    auto *value = new TextFieldColors(TextFieldColors::Variant::Outlined);
    style::apply(value, indicatorOverrides(overrides));
    return value;
}

TextFieldColors *OutlinedTextFieldDefaults::tonalColors(const QVariantMap &overrides) const
{
    auto *value = new TextFieldColors(TextFieldColors::Variant::TonalOutlined);
    style::apply(value, indicatorOverrides(overrides));
    return value;
}

} // namespace md3e
