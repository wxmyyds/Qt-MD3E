#include "IconButtonDefaults.h"

namespace md3e {

QString IconButtonDefaults::sizeKey(qreal height) const
{
    if (height <= 34) return QStringLiteral("extraSmall");
    if (height <= 46) return QStringLiteral("small");
    if (height <= 72) return QStringLiteral("medium");
    if (height <= 112) return QStringLiteral("large");
    return QStringLiteral("extraLarge");
}

QSizeF IconButtonDefaults::containerSize(const QString &key, int option) const
{
    const auto s = sizeTokens("iconButton.sizes", key);
    const auto width = option == Narrow ? QStringLiteral("narrow") : option == Wide ? QStringLiteral("wide") : QStringLiteral("uniform");
    return {s.value(QStringLiteral("widths")).toMap().value(width).toReal(), s.value(QStringLiteral("height")).toReal()};
}

QSizeF IconButtonDefaults::extraSmallContainerSize(int option) const
{
    return containerSize(QStringLiteral("extraSmall"), option);
}

QSizeF IconButtonDefaults::smallContainerSize(int option) const
{
    return containerSize(QStringLiteral("small"), option);
}

QSizeF IconButtonDefaults::mediumContainerSize(int option) const
{
    return containerSize(QStringLiteral("medium"), option);
}

QSizeF IconButtonDefaults::largeContainerSize(int option) const
{
    return containerSize(QStringLiteral("large"), option);
}

QSizeF IconButtonDefaults::extraLargeContainerSize(int option) const
{
    return containerSize(QStringLiteral("extraLarge"), option);
}

qreal IconButtonDefaults::iconSizeFor(qreal height) const
{
    return sizeTokens("iconButton.sizes", sizeKey(height)).value(QStringLiteral("icon")).toReal();
}

qreal IconButtonDefaults::outlineWidthFor(qreal height) const
{
    return sizeTokens("iconButton.sizes", sizeKey(height)).value(QStringLiteral("outline")).toReal();
}

IconButtonShapes * IconButtonDefaults::shapes(const QVariantMap &overrides) const
{
    auto *value = new IconButtonShapes;
    value->setShape(smallRoundShape());
    value->setPressedShape(smallPressedShape());
    style::apply(value, overrides);
    return value;
}

IconButtonShapes * IconButtonDefaults::shapesFor(qreal height, bool square) const
{
    const auto s = sizeTokens("iconButton.sizes", sizeKey(height));
    const auto corner = s.value(QStringLiteral("square"));
    const auto full = Appearance::token("shapes.full");
    return shapes({{QStringLiteral("shape"), square ? corner : full},
                   {QStringLiteral("pressedShape"), s.value(QStringLiteral("pressed"))}});
}

IconButtonColors * IconButtonDefaults::iconButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconButtonColors(IconButtonColors::Variant::Standard);
    value->set_followHostContentColor(!overrides.contains(QStringLiteral("contentColor")));
    style::apply(value, overrides);
    return value;
}

IconButtonColors * IconButtonDefaults::iconButtonVibrantColors(const QVariantMap &overrides) const
{
    auto *value = new IconButtonColors(IconButtonColors::Variant::Vibrant);
    value->set_followHostContentColor(false);
    style::apply(value, overrides);
    return value;
}

IconButtonColors * IconButtonDefaults::filledIconButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconButtonColors(IconButtonColors::Variant::Filled);
    value->set_followHostContentColor(false);
    style::apply(value, overrides);
    return value;
}

IconButtonColors * IconButtonDefaults::filledTonalIconButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconButtonColors(IconButtonColors::Variant::Tonal);
    value->set_followHostContentColor(false);
    style::apply(value, overrides);
    return value;
}

IconButtonColors * IconButtonDefaults::outlinedIconButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconButtonColors(IconButtonColors::Variant::Outlined);
    value->set_followHostContentColor(false);
    style::apply(value, overrides);
    return value;
}

IconToggleButtonShapes * IconButtonDefaults::toggleableShapes(const QVariantMap &overrides) const
{
    auto *value = new IconToggleButtonShapes;
    value->setShape(smallRoundShape());
    value->setPressedShape(smallPressedShape());
    value->setCheckedShape(smallSelectedRoundShape());
    style::apply(value, overrides);
    return value;
}

IconToggleButtonShapes * IconButtonDefaults::toggleableShapesFor(qreal height, bool square) const
{
    const auto s = sizeTokens("iconButton.sizes", sizeKey(height));
    const auto corner = s.value(QStringLiteral("square"));
    const auto full = Appearance::token("shapes.full");
    return toggleableShapes({{QStringLiteral("shape"), square ? corner : full},
                   {QStringLiteral("pressedShape"), s.value(QStringLiteral("pressed"))},
                   {QStringLiteral("checkedShape"), square ? full : corner}});
}

IconToggleButtonColors * IconButtonDefaults::iconToggleButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconToggleButtonColors(IconToggleButtonColors::Variant::Standard);
    value->set_followToolbarColors(overrides.isEmpty());
    style::apply(value, overrides);
    return value;
}

IconToggleButtonColors * IconButtonDefaults::iconToggleButtonVibrantColors(const QVariantMap &overrides) const
{
    auto *value = new IconToggleButtonColors(IconToggleButtonColors::Variant::Vibrant);
    value->set_followToolbarColors(false);
    style::apply(value, overrides);
    return value;
}

IconToggleButtonColors * IconButtonDefaults::filledIconToggleButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconToggleButtonColors(IconToggleButtonColors::Variant::Filled);
    value->set_followToolbarColors(false);
    style::apply(value, overrides);
    return value;
}

IconToggleButtonColors * IconButtonDefaults::filledTonalIconToggleButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconToggleButtonColors(IconToggleButtonColors::Variant::Tonal);
    value->set_followToolbarColors(overrides.isEmpty());
    style::apply(value, overrides);
    return value;
}

IconToggleButtonColors * IconButtonDefaults::outlinedIconToggleButtonColors(const QVariantMap &overrides) const
{
    auto *value = new IconToggleButtonColors(IconToggleButtonColors::Variant::Outlined);
    value->set_followToolbarColors(false);
    style::apply(value, overrides);
    return value;
}

IconToggleButtonColors * IconButtonDefaults::outlinedIconToggleButtonVibrantColors(const QVariantMap &overrides) const
{
    return outlinedIconToggleButtonColors(overrides);
}

QVariantMap IconButtonDefaults::outlinedIconButtonBorder(bool enabled, qreal height) const
{
    auto *colors = ThemeController::instance()->colors();
    return stroke(outlineWidthFor(height), enabled ? colors->outlineVariant() : ColorPalette::applyAlpha(colors->onSurface(), 0.12));
}

QVariant IconButtonDefaults::outlinedIconToggleButtonBorder(bool enabled, bool checked, qreal height) const
{
    if (checked) return QVariant::fromValue(nullptr);
    return outlinedIconButtonBorder(enabled, height);
}

QVariant IconButtonDefaults::outlinedIconToggleButtonVibrantBorder(bool enabled, bool checked, qreal height) const
{
    if (checked) return QVariant::fromValue(nullptr);
    return outlinedIconButtonBorder(enabled, height);
}

} // namespace md3e
