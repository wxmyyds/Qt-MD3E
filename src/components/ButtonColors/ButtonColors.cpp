#include "ButtonColors.h"

namespace md3e {

ButtonColors::ButtonColors(QObject *parent) : ButtonColors(Variant::Filled, parent) {}

ButtonColors::ButtonColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ButtonColors::refresh);
    refresh();
}

void ButtonColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const auto container = m_variant == Variant::Elevated ? palette->surfaceContainerLow()
        : m_variant == Variant::Tonal ? palette->secondaryContainer()
        : m_variant == Variant::Outlined || m_variant == Variant::Text ? QColor(Qt::transparent)
        : palette->primary();
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    const auto content = m_variant == Variant::Elevated || m_variant == Variant::Text ? palette->primary()
        : m_variant == Variant::Tonal ? palette->onSecondaryContainer()
        : m_variant == Variant::Outlined ? palette->onSurfaceVariant()
        : palette->onPrimary();
    if (m_contentColor.followsTheme() && m_contentColor.update(content))
        emit contentColorChanged();
    const auto disabledContainer = m_variant == Variant::Tonal ? ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("button.tonalDisabledContainerOpacity").toReal())
        : m_variant == Variant::Outlined || m_variant == Variant::Text ? QColor(Qt::transparent)
        : ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("button.disabledContainerOpacity").toReal());
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(disabledContainer))
        emit disabledContainerColorChanged();
    const auto disabledContent = ColorPalette::applyAlpha(palette->onSurfaceVariant(), Appearance::token("button.disabledContentOpacity").toReal());
    if (m_disabledContentColor.followsTheme() && m_disabledContentColor.update(disabledContent))
        emit disabledContentColorChanged();
}

void ButtonColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void ButtonColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void ButtonColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void ButtonColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

ButtonColors *ButtonColors::copy(const QVariantMap &overrides) const
{
    auto *result = new ButtonColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
