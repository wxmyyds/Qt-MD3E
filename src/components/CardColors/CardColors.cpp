#include "CardColors.h"

namespace md3e {

CardColors::CardColors(QObject *parent) : CardColors(Variant::Filled, parent) {}

CardColors::CardColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &CardColors::refresh);
    refresh();
}

void CardColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const auto container = m_variant == Variant::Elevated ? palette->surfaceContainerLow()
        : m_variant == Variant::Outlined ? palette->surface()
        : palette->surfaceContainerHighest();
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    if (m_contentColor.followsTheme() && m_contentColor.update(palette->onSurface()))
        emit contentColorChanged();
    const auto disabledContainer = m_variant == Variant::Elevated || m_variant == Variant::Outlined ? palette->surface()
        : style::tint(palette->surfaceContainerHighest(), ColorPalette::applyAlpha(palette->surfaceContainerHighest(), Appearance::token("card.disabledContainerOpacity").toReal()));
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(disabledContainer))
        emit disabledContainerColorChanged();
    const auto disabledContent = ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("card.disabledContentOpacity").toReal());
    if (m_disabledContentColor.followsTheme() && m_disabledContentColor.update(disabledContent))
        emit disabledContentColorChanged();
}

void CardColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void CardColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void CardColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void CardColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

CardColors *CardColors::copy(const QVariantMap &overrides) const
{
    auto *result = new CardColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
