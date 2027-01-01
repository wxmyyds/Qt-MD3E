#include "IconButtonColors.h"

namespace md3e {

IconButtonColors::IconButtonColors(QObject *parent) : IconButtonColors(Variant::Standard, parent) {}

IconButtonColors::IconButtonColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &IconButtonColors::refresh);
    refresh();
}

void IconButtonColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const auto container = m_variant == Variant::Filled ? palette->primary()
        : m_variant == Variant::Tonal ? palette->secondaryContainer()
        : QColor(Qt::transparent);
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    const auto content = m_variant == Variant::Filled ? palette->onPrimary()
        : m_variant == Variant::Tonal ? palette->onSecondaryContainer()
        : palette->onSurfaceVariant();
    if (m_contentColor.followsTheme() && m_contentColor.update(content))
        emit contentColorChanged();
    const auto disabledContainer = m_variant == Variant::Filled || m_variant == Variant::Tonal ? ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("iconButton.disabledContainerOpacity").toReal())
        : QColor(Qt::transparent);
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(disabledContainer))
        emit disabledContainerColorChanged();
    const auto disabledContent = m_variant == Variant::Vibrant ? ColorPalette::applyAlpha(palette->onSurfaceVariant(), Appearance::token("iconButton.disabledContentOpacity").toReal())
        : ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("iconButton.disabledContentOpacity").toReal());
    if (m_disabledContentColor.followsTheme() && m_disabledContentColor.update(disabledContent))
        emit disabledContentColorChanged();
}

void IconButtonColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void IconButtonColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void IconButtonColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void IconButtonColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

void IconButtonColors::set_followHostContentColor(bool value)
{
    if (!m__followHostContentColor.assign(value))
        return;
    emit _followHostContentColorChanged();
}

IconButtonColors *IconButtonColors::copy(const QVariantMap &overrides) const
{
    auto *result = new IconButtonColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
