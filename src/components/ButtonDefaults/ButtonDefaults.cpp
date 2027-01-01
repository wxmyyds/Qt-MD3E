#include "ButtonDefaults.h"

namespace md3e {

QString ButtonDefaults::_keyForHeight(qreal height) const
{
    if (height < minHeight()) return QStringLiteral("extraSmall");
    if (height < mediumContainerHeight()) return QStringLiteral("small");
    if (height < largeContainerHeight()) return QStringLiteral("medium");
    if (height < extraLargeContainerHeight()) return QStringLiteral("large");
    return QStringLiteral("extraLarge");
}

QString ButtonDefaults::shapeKey(qreal height) const
{
    if (height <= (extraSmallContainerHeight() + minHeight()) / 2) return QStringLiteral("extraSmall");
    if (height <= (minHeight() + mediumContainerHeight()) / 2) return QStringLiteral("small");
    if (height <= (mediumContainerHeight() + largeContainerHeight()) / 2) return QStringLiteral("medium");
    if (height <= (largeContainerHeight() + extraLargeContainerHeight()) / 2) return QStringLiteral("large");
    return QStringLiteral("extraLarge");
}

QVariantMap ButtonDefaults::paddingForKey(const QString &key) const
{
    const auto s = sizeTokens("button.sizes", key);
    const qreal x = s.value(QStringLiteral("padding")).toReal();
    const qreal y = s.value(QStringLiteral("verticalPadding")).toReal();
    return padding(x, y, x, y);
}

QVariantMap ButtonDefaults::contentPaddingFor(qreal height, bool, bool) const
{
    return paddingForKey(_keyForHeight(height));
}

qreal ButtonDefaults::iconSizeFor(qreal height) const
{
    return sizeTokens("button.sizes", _keyForHeight(height)).value(QStringLiteral("icon")).toReal();
}

qreal ButtonDefaults::iconSpacingFor(qreal height) const
{
    return sizeTokens("button.sizes", _keyForHeight(height)).value(QStringLiteral("gap")).toReal();
}

qreal ButtonDefaults::outlineWidthFor(qreal height) const
{
    return sizeTokens("button.sizes", _keyForHeight(height)).value(QStringLiteral("outline")).toReal();
}

QObject * ButtonDefaults::textStyleFor(qreal height) const
{
    return sizeTokens("button.sizes", _keyForHeight(height)).value(QStringLiteral("font")).value<QObject *>();
}

ButtonShapes * ButtonDefaults::shapes(const QVariantMap &overrides) const
{
    return style::make<ButtonShapes>(overrides);
}

ButtonShapes * ButtonDefaults::shapesFor(qreal height) const
{
    const auto s = sizeTokens("button.sizes", shapeKey(height));
    return shapes({{QStringLiteral("shape"), shape()},
                   {QStringLiteral("pressedShape"), s.value(QStringLiteral("pressed"))}});
}

ButtonShapes * ButtonDefaults::squareShapesFor(qreal height) const
{
    const auto s = sizeTokens("button.sizes", shapeKey(height));
    return shapes({{QStringLiteral("shape"), s.value(QStringLiteral("square"))},
                   {QStringLiteral("pressedShape"), s.value(QStringLiteral("pressed"))}});
}

ButtonColors * ButtonDefaults::buttonColors(const QVariantMap &overrides) const
{
    auto *value = new ButtonColors(ButtonColors::Variant::Filled);
    style::apply(value, overrides);
    return value;
}

ButtonElevation * ButtonDefaults::buttonElevation(const QVariantMap &overrides) const
{
    auto *value = new ButtonElevation;
    value->setDefaultElevation(0);
    value->setPressedElevation(0);
    value->setFocusedElevation(0);
    value->setHoveredElevation(1);
    value->setDisabledElevation(0);
    style::apply(value, overrides);
    return value;
}

ButtonColors * ButtonDefaults::elevatedButtonColors(const QVariantMap &overrides) const
{
    auto *value = new ButtonColors(ButtonColors::Variant::Elevated);
    style::apply(value, overrides);
    return value;
}

ButtonElevation * ButtonDefaults::elevatedButtonElevation(const QVariantMap &overrides) const
{
    auto *value = new ButtonElevation;
    value->setDefaultElevation(1);
    value->setPressedElevation(1);
    value->setFocusedElevation(1);
    value->setHoveredElevation(3);
    value->setDisabledElevation(0);
    style::apply(value, overrides);
    return value;
}

ButtonColors * ButtonDefaults::filledTonalButtonColors(const QVariantMap &overrides) const
{
    auto *value = new ButtonColors(ButtonColors::Variant::Tonal);
    style::apply(value, overrides);
    return value;
}

ButtonElevation * ButtonDefaults::filledTonalButtonElevation(const QVariantMap &overrides) const
{
    auto *value = new ButtonElevation;
    value->setDefaultElevation(0);
    value->setPressedElevation(0);
    value->setFocusedElevation(0);
    value->setHoveredElevation(1);
    value->setDisabledElevation(0);
    style::apply(value, overrides);
    return value;
}

ButtonColors * ButtonDefaults::outlinedButtonColors(const QVariantMap &overrides) const
{
    auto *value = new ButtonColors(ButtonColors::Variant::Outlined);
    style::apply(value, overrides);
    return value;
}

ButtonColors * ButtonDefaults::textButtonColors(const QVariantMap &overrides) const
{
    auto *value = new ButtonColors(ButtonColors::Variant::Text);
    style::apply(value, overrides);
    return value;
}

QVariantMap ButtonDefaults::outlinedButtonBorder(bool enabled, qreal height) const
{
    const auto color = ThemeController::instance()->colors()->outlineVariant();
    return stroke(outlineWidthFor(height < 0 ? minHeight() : height), enabled ? color :
        ColorPalette::applyAlpha(color, Appearance::token("button.disabledOutlineOpacity").toReal()));
}

} // namespace md3e
