#include "ToggleButtonColors.h"

namespace md3e {

ToggleButtonColors::ToggleButtonColors(QObject *parent) : ToggleButtonColors(Variant::Filled, parent) {}

ToggleButtonColors::ToggleButtonColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ToggleButtonColors::refresh);
    refresh();
}

void ToggleButtonColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const auto container = m_variant == Variant::Tonal ? palette->secondaryContainer()
        : m_variant == Variant::Outlined ? QColor(Qt::transparent)
        : m_variant == Variant::Elevated ? palette->surfaceContainerLow()
        : palette->surfaceContainer();
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    const auto content = m_variant == Variant::Tonal ? palette->onSecondaryContainer()
        : m_variant == Variant::Elevated ? palette->primary()
        : palette->onSurfaceVariant();
    if (m_contentColor.followsTheme() && m_contentColor.update(content))
        emit contentColorChanged();
    const auto disabledContainer = m_variant == Variant::Tonal ? ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("button.tonalDisabledContainerOpacity").toReal())
        : m_variant == Variant::Outlined ? QColor(Qt::transparent)
        : ColorPalette::applyAlpha(palette->onSurface(), Appearance::token("button.disabledContainerOpacity").toReal());
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(disabledContainer))
        emit disabledContainerColorChanged();
    const auto disabledContent = ColorPalette::applyAlpha(palette->onSurfaceVariant(), Appearance::token("button.disabledContentOpacity").toReal());
    if (m_disabledContentColor.followsTheme() && m_disabledContentColor.update(disabledContent))
        emit disabledContentColorChanged();
    const auto checkedContainer = m_variant == Variant::Tonal ? palette->secondary()
        : m_variant == Variant::Outlined ? palette->inverseSurface()
        : palette->primary();
    if (m_checkedContainerColor.followsTheme() && m_checkedContainerColor.update(checkedContainer))
        emit checkedContainerColorChanged();
    const auto checkedContent = m_variant == Variant::Tonal ? palette->onSecondary()
        : m_variant == Variant::Outlined ? palette->inverseOnSurface()
        : palette->onPrimary();
    if (m_checkedContentColor.followsTheme() && m_checkedContentColor.update(checkedContent))
        emit checkedContentColorChanged();
}

void ToggleButtonColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void ToggleButtonColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void ToggleButtonColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void ToggleButtonColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

void ToggleButtonColors::setCheckedContainerColor(QColor value)
{
    if (!m_checkedContainerColor.assign(value))
        return;
    emit checkedContainerColorChanged();
}

void ToggleButtonColors::setCheckedContentColor(QColor value)
{
    if (!m_checkedContentColor.assign(value))
        return;
    emit checkedContentColorChanged();
}

ToggleButtonColors *ToggleButtonColors::copy(const QVariantMap &overrides) const
{
    auto *result = new ToggleButtonColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
