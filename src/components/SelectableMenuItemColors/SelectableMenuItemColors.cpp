#include "SelectableMenuItemColors.h"

namespace md3e {

SelectableMenuItemColors::SelectableMenuItemColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SelectableMenuItemColors::refresh);
    refresh();
}

void SelectableMenuItemColors::refresh()
{
    const auto *p = ThemeController::instance()->colors();
    const auto text = m_vibrant ? p->onTertiaryContainer() : p->onSurface();
    const auto icon = m_vibrant ? p->onTertiaryContainer() : p->onSurfaceVariant();
    const auto disabled = ColorPalette::applyAlpha(text, Appearance::token("menu.disabledOpacity").toReal());
    const auto container = m_vibrant ? p->tertiaryContainer() : p->surfaceContainerLow();
    const auto selected = m_vibrant ? p->onTertiary() : p->onTertiaryContainer();
    if (m_textColor.followsTheme() && m_textColor.update(text))
        emit textColorChanged();
    if (m_leadingIconColor.followsTheme() && m_leadingIconColor.update(icon))
        emit leadingIconColorChanged();
    if (m_disabledTextColor.followsTheme() && m_disabledTextColor.update(disabled))
        emit disabledTextColorChanged();
    if (m_disabledLeadingIconColor.followsTheme() && m_disabledLeadingIconColor.update(disabled))
        emit disabledLeadingIconColorChanged();
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(container))
        emit disabledContainerColorChanged();
    if (m_trailingContentColor.followsTheme() && m_trailingContentColor.update(icon))
        emit trailingContentColorChanged();
    if (m_disabledTrailingContentColor.followsTheme() && m_disabledTrailingContentColor.update(disabled))
        emit disabledTrailingContentColorChanged();
    if (m_selectedTextColor.followsTheme() && m_selectedTextColor.update(selected))
        emit selectedTextColorChanged();
    if (m_selectedContainerColor.followsTheme() && m_selectedContainerColor.update(m_vibrant ? p->tertiary() : p->tertiaryContainer()))
        emit selectedContainerColorChanged();
    if (m_selectedLeadingIconColor.followsTheme() && m_selectedLeadingIconColor.update(selected))
        emit selectedLeadingIconColorChanged();
    if (m_selectedTrailingContentColor.followsTheme() && m_selectedTrailingContentColor.update(selected))
        emit selectedTrailingContentColorChanged();
}

void SelectableMenuItemColors::setTextColor(QColor value)
{
    if (!m_textColor.assign(value))
        return;
    emit textColorChanged();
}

void SelectableMenuItemColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void SelectableMenuItemColors::setLeadingIconColor(QColor value)
{
    if (!m_leadingIconColor.assign(value))
        return;
    emit leadingIconColorChanged();
}

void SelectableMenuItemColors::setTrailingContentColor(QColor value)
{
    if (!m_trailingContentColor.assign(value))
        return;
    emit trailingContentColorChanged();
}

void SelectableMenuItemColors::setDisabledTextColor(QColor value)
{
    if (!m_disabledTextColor.assign(value))
        return;
    emit disabledTextColorChanged();
}

void SelectableMenuItemColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void SelectableMenuItemColors::setDisabledLeadingIconColor(QColor value)
{
    if (!m_disabledLeadingIconColor.assign(value))
        return;
    emit disabledLeadingIconColorChanged();
}

void SelectableMenuItemColors::setDisabledTrailingContentColor(QColor value)
{
    if (!m_disabledTrailingContentColor.assign(value))
        return;
    emit disabledTrailingContentColorChanged();
}

void SelectableMenuItemColors::setSelectedTextColor(QColor value)
{
    if (!m_selectedTextColor.assign(value))
        return;
    emit selectedTextColorChanged();
}

void SelectableMenuItemColors::setSelectedContainerColor(QColor value)
{
    if (!m_selectedContainerColor.assign(value))
        return;
    emit selectedContainerColorChanged();
}

void SelectableMenuItemColors::setSelectedLeadingIconColor(QColor value)
{
    if (!m_selectedLeadingIconColor.assign(value))
        return;
    emit selectedLeadingIconColorChanged();
}

void SelectableMenuItemColors::setSelectedTrailingContentColor(QColor value)
{
    if (!m_selectedTrailingContentColor.assign(value))
        return;
    emit selectedTrailingContentColorChanged();
}

SelectableMenuItemColors *SelectableMenuItemColors::copy(const QVariantMap &overrides) const
{
    auto *result = new SelectableMenuItemColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
