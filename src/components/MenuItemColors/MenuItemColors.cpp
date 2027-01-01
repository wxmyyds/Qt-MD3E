#include "MenuItemColors.h"

namespace md3e {

MenuItemColors::MenuItemColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &MenuItemColors::refresh);
    refresh();
}

void MenuItemColors::refresh()
{
    const auto *p = ThemeController::instance()->colors();
    const auto text = m_vibrant ? p->onTertiaryContainer() : p->onSurface();
    const auto icon = m_vibrant ? p->onTertiaryContainer() : p->onSurfaceVariant();
    const auto disabled = ColorPalette::applyAlpha(text, Appearance::token("menu.disabledOpacity").toReal());
    const auto container = m_vibrant ? p->tertiaryContainer() : p->surfaceContainerLow();
    if (m_textColor.followsTheme() && m_textColor.update(text))
        emit textColorChanged();
    if (m_leadingIconColor.followsTheme() && m_leadingIconColor.update(icon))
        emit leadingIconColorChanged();
    if (m_disabledTextColor.followsTheme() && m_disabledTextColor.update(disabled))
        emit disabledTextColorChanged();
    if (m_disabledLeadingIconColor.followsTheme() && m_disabledLeadingIconColor.update(disabled))
        emit disabledLeadingIconColorChanged();
    if (m_containerColor.followsTheme() && m_containerColor.update(m_vibrant ? container : QColor(Qt::transparent)))
        emit containerColorChanged();
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(m_vibrant ? container : QColor(Qt::transparent)))
        emit disabledContainerColorChanged();
    if (m_trailingIconColor.followsTheme() && m_trailingIconColor.update(icon))
        emit trailingIconColorChanged();
    if (m_disabledTrailingIconColor.followsTheme() && m_disabledTrailingIconColor.update(disabled))
        emit disabledTrailingIconColorChanged();
}

void MenuItemColors::setTextColor(QColor value)
{
    if (!m_textColor.assign(value))
        return;
    emit textColorChanged();
}

void MenuItemColors::setLeadingIconColor(QColor value)
{
    if (!m_leadingIconColor.assign(value))
        return;
    emit leadingIconColorChanged();
}

void MenuItemColors::setTrailingIconColor(QColor value)
{
    if (!m_trailingIconColor.assign(value))
        return;
    emit trailingIconColorChanged();
}

void MenuItemColors::setDisabledTextColor(QColor value)
{
    if (!m_disabledTextColor.assign(value))
        return;
    emit disabledTextColorChanged();
}

void MenuItemColors::setDisabledLeadingIconColor(QColor value)
{
    if (!m_disabledLeadingIconColor.assign(value))
        return;
    emit disabledLeadingIconColorChanged();
}

void MenuItemColors::setDisabledTrailingIconColor(QColor value)
{
    if (!m_disabledTrailingIconColor.assign(value))
        return;
    emit disabledTrailingIconColorChanged();
}

void MenuItemColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void MenuItemColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

MenuItemColors *MenuItemColors::copy(const QVariantMap &overrides) const
{
    auto *result = new MenuItemColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
