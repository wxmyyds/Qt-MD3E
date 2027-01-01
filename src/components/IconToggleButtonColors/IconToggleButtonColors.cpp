#include "IconToggleButtonColors.h"

namespace md3e {

IconToggleButtonColors::IconToggleButtonColors(QObject *parent) : IconToggleButtonColors(Variant::Standard, parent) {}

IconToggleButtonColors::IconToggleButtonColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &IconToggleButtonColors::refresh);
    refresh();
}

void IconToggleButtonColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const auto container = m_variant == Variant::Filled ? palette->surfaceContainer()
        : m_variant == Variant::Tonal ? palette->secondaryContainer()
        : QColor(Qt::transparent);
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    const auto content = m_variant == Variant::Tonal ? palette->onSecondaryContainer()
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
    const auto checkedContainer = m_variant == Variant::Filled ? palette->primary()
        : m_variant == Variant::Tonal ? palette->secondary()
        : m_variant == Variant::Outlined ? palette->inverseSurface()
        : QColor(Qt::transparent);
    if (m_checkedContainerColor.followsTheme() && m_checkedContainerColor.update(checkedContainer))
        emit checkedContainerColorChanged();
    const auto checkedContent = m_variant == Variant::Filled ? palette->onPrimary()
        : m_variant == Variant::Tonal ? palette->onSecondary()
        : m_variant == Variant::Outlined ? palette->inverseOnSurface()
        : palette->primary();
    if (m_checkedContentColor.followsTheme() && m_checkedContentColor.update(checkedContent))
        emit checkedContentColorChanged();
}

void IconToggleButtonColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void IconToggleButtonColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void IconToggleButtonColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void IconToggleButtonColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

void IconToggleButtonColors::setCheckedContainerColor(QColor value)
{
    if (!m_checkedContainerColor.assign(value))
        return;
    emit checkedContainerColorChanged();
}

void IconToggleButtonColors::setCheckedContentColor(QColor value)
{
    if (!m_checkedContentColor.assign(value))
        return;
    emit checkedContentColorChanged();
}

void IconToggleButtonColors::set_followToolbarColors(bool value)
{
    if (!m__followToolbarColors.assign(value))
        return;
    emit _followToolbarColorsChanged();
}

IconToggleButtonColors *IconToggleButtonColors::copy(const QVariantMap &overrides) const
{
    auto *result = new IconToggleButtonColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
